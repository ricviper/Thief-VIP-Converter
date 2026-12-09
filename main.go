package main

import (
	"archive/zip"
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"strings"
	"unicode/utf8"
)

func recode(b []byte, enc, target string) ([]byte, error) {
	if target == "preserve" {
		return b, nil
	}
	var r []rune
	if strings.HasPrefix(enc, "auto:") {
		if utf8.Valid(b) {
			enc = "utf8"
		} else {
			enc = strings.TrimPrefix(enc, "auto:")
		}
	}
	if enc == "utf8" {
		b = bytes.TrimPrefix(b, []byte{0xef, 0xbb, 0xbf})
		if !utf8.Valid(b) {
			return nil, errors.New("invalid UTF-8")
		}
		r = []rune(string(b))
	} else {
		t, ok := tables[enc]
		if !ok {
			return nil, errors.New("unknown source encoding")
		}
		for i := 0; i < len(b); i++ {
			c, ok := t[int(b[i])]
			if !ok && i+1 < len(b) {
				c, ok = t[int(b[i])*256+int(b[i+1])]
				if ok {
					i++
				}
			}
			if !ok {
				return nil, fmt.Errorf("invalid byte at %d", i)
			}
			r = append(r, c)
		}
	}
	if target == "utf8" {
		return []byte(string(r)), nil
	}
	rev, ok := reverse[target]
	if !ok {
		return nil, errors.New("unknown target encoding")
	}
	out := []byte{}
	for _, c := range r {
		v, ok := rev[c]
		if !ok {
			return nil, fmt.Errorf("%s cannot represent U+%04X (%c)", target, c, c)
		}
		if v > 255 {
			out = append(out, byte(v>>8))
		}
		out = append(out, byte(v))
	}
	return out, nil
}
func normalize(n, lang, srcfolder string) string {
	a := strings.Split(n, "/")
	for i := 1; i < len(a)-1; i++ {
		if (i == 1 || (i == 2 && strings.EqualFold(a[0], "intrface") && strings.HasPrefix(strings.ToLower(a[1]), "miss"))) && (strings.EqualFold(a[0], "books") || strings.EqualFold(a[0], "intrface") || strings.EqualFold(a[0], "strings") || strings.EqualFold(a[0], "subtitles")) && strings.EqualFold(a[i], srcfolder) && srcfolder != "" {
			a[i] = lang
		}
	}
	return strings.Join(a, "/")
}
func cleanInput(s string) string { return strings.Trim(strings.TrimSpace(s), "\"") }
func convert(in, mode, id, prefix, enc, dest, lang, srcfolder, title, author, version, desc, outdir string) (string, error) {
	if !regexp.MustCompile(`^[A-Za-z0-9_-]+$`).MatchString(prefix) {
		return "", errors.New("invalid prefix")
	}
	if mode == "workshop" {
		if !regexp.MustCompile(`^[0-9]+$`).MatchString(id) {
			return "", errors.New("invalid Workshop ID")
		}
	} else if mode == "manual" {
		id = filepath.Base(strings.ReplaceAll(id, "\\", "/"))
		ext := filepath.Ext(id)
		if strings.EqualFold(ext, ".zip") || strings.EqualFold(ext, ".kpf") {
			id = strings.TrimSuffix(id, ext)
		}
		id = strings.ReplaceAll(id, ".", "_")
		if !regexp.MustCompile(`^[A-Za-z0-9_-]+$`).MatchString(id) {
			return "", errors.New("unsupported FM filename; use ASCII letters, digits, underscore, hyphen")
		}
	} else {
		return "", errors.New("invalid mode")
	}
	if title == "" {
		return "", errors.New("title required")
	}
	if version == "" {
		version = "1.0"
	}
	if desc == "" {
		desc = "Translation for Thief Remastered"
	}
	target := filepath.Join(outdir, prefix+"_"+id+".kpf")
	if _, e := os.Stat(target); !os.IsNotExist(e) {
		return "", errors.New("output already exists or inaccessible")
	}
	z, e := zip.OpenReader(in)
	if e != nil {
		return "", e
	}
	defer z.Close()
	tmp, e := os.CreateTemp(outdir, "vip-*.tmp")
	if e != nil {
		return "", e
	}
	defer os.Remove(tmp.Name())
	defer tmp.Close()
	w := zip.NewWriter(tmp)
	seen := map[string]bool{}
	outputSeen := map[string]bool{}
	normalized := 0
	var total uint64
	converted, preserved := 0, 0
	for _, f := range z.File {
		n := f.Name
		key := strings.ToLower(strings.TrimSuffix(n, "/"))
		if n == "" || strings.ContainsAny(n, "\\:\x00") || strings.HasPrefix(n, "/") || path.Clean(strings.TrimSuffix(n, "/")) != strings.TrimSuffix(n, "/") || strings.HasPrefix(n, "../") || n == ".." || seen[key] || f.Mode()&os.ModeSymlink != 0 {
			return "", fmt.Errorf("unsafe/duplicate path: %s", n)
		}
		seen[key] = true
		if f.FileInfo().IsDir() {
			continue
		}
		old := n
		n = normalize(n, lang, srcfolder)
		if old != n {
			normalized++
		}
		nk := strings.ToLower(n)
		if outputSeen[nk] {
			return "", fmt.Errorf("normalized path collision: %s", n)
		}
		outputSeen[nk] = true
		if key == "modinfo.json" {
			return "", errors.New("input already contains root modinfo.json; use original translation ZIP")
		}
		if f.UncompressedSize64 > 64<<20 || total+f.UncompressedSize64 > 512<<20 {
			return "", errors.New("archive size limit")
		}
		total += f.UncompressedSize64
		rc, e := f.Open()
		if e != nil {
			return "", e
		}
		b, e := io.ReadAll(io.LimitReader(rc, 64<<20+1))
		rc.Close()
		if e != nil {
			return "", e
		}
		if uint64(len(b)) != f.UncompressedSize64 {
			return "", errors.New("size mismatch")
		}
		ext := strings.ToLower(path.Ext(n))
		if ext == ".str" || ext == ".sub" || ext == ".srt" {
			b, e = recode(b, enc, dest)
			if e != nil {
				return "", fmt.Errorf("%s: %w", n, e)
			}
			if dest == "utf8" && ext == ".str" {
				header := regexp.MustCompile(`(?i)^[ \t]*//[ \t]*encoding[ \t]*:[^\r\n]*`)
				if header.Match(b) {
					b = header.ReplaceAll(b, []byte("// encoding: utf-8"))
				} else {
					nl := "\n"
					if bytes.Contains(b, []byte("\r\n")) {
						nl = "\r\n"
					}
					b = append([]byte("// encoding: utf-8"+nl), b...)
				}
			}
			if dest != "utf8" && dest != "preserve" && ext == ".str" && regexp.MustCompile(`(?i)^[ \t]*//[ \t]*encoding[ \t]*:`).Match(b) {
				return "", fmt.Errorf("%s: existing encoding declaration; choose UTF-8 or preserve", n)
			}
			converted++
		} else {
			if ext == ".fon" && !bytes.HasPrefix(b, []byte("VFONT")) {
				fmt.Println("WARNING: possible legacy binary font:", n)
			}
			preserved++
		}
		dst, e := w.Create(n)
		if e != nil {
			return "", e
		}
		if _, e = dst.Write(b); e != nil {
			return "", e
		}
	}
	if normalized == 0 && srcfolder != lang {
		return "", errors.New("source language directory not found; verify folder name")
	}
	if converted == 0 {
		return "", errors.New("no STR files found")
	}
	m, e := json.MarshalIndent(map[string]string{"title": title, "author": author, "version": version, "description": desc}, "", "  ")
	if e != nil {
		return "", e
	}
	d, e := w.Create("modinfo.json")
	if e != nil {
		return "", e
	}
	if _, e = d.Write(m); e != nil {
		return "", e
	}
	if e = w.Close(); e != nil {
		return "", e
	}
	if e = tmp.Close(); e != nil {
		return "", e
	}
	check, e := zip.OpenReader(tmp.Name())
	if e != nil {
		return "", e
	}
	for _, f := range check.File {
		r, e := f.Open()
		if e != nil {
			check.Close()
			return "", e
		}
		_, e = io.Copy(io.Discard, r)
		r.Close()
		if e != nil {
			check.Close()
			return "", e
		}
	}
	check.Close()
	if _, e = os.Stat(target); !os.IsNotExist(e) {
		return "", errors.New("output exists")
	}
	if e = os.Link(tmp.Name(), target); e != nil {
		return "", fmt.Errorf("cannot publish output (NTFS required): %w", e)
	}
	return fmt.Sprintf("%s\nText files: %d | Other preserved: %d | %s -> %s | Renamed paths: %d", target, converted, preserved, enc, dest, normalized), nil
}
func main() {
	a := os.Args[1:]
	if len(a) != 13 {
		fmt.Fprintln(os.Stderr, "Expected 13 arguments")
		os.Exit(2)
	}
	valid := map[string]bool{"en": true, "es": true, "ja": true, "it": true, "de": true, "fr": true, "zh-Hant": true, "zh-Hans": true}
	if !valid[a[6]] {
		fmt.Fprintln(os.Stderr, "Invalid language ID")
		os.Exit(2)
	}
	r, e := convert(a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12])
	if e != nil {
		fmt.Fprintln(os.Stderr, e)
		os.Exit(1)
	}
	fmt.Println(r)
}
