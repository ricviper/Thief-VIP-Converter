# VIP_Thief FM Translation Converter

Thief Gold FM translations to Thief Remastered

> **Development and testing notice:** VIP_Thief FM Translation Converter is currently in an active community testing phase. Initial results have been very promising, but full compatibility across languages, fan missions, subtitles and game editions has not yet been established. We are collecting real-world reports from players and translators to help validate and improve the tool. Share test results and suggestions in [GitHub Discussions](https://github.com/ricviper/VIP_Thief-FM-Translation-Converter/discussions), and reproducible bugs in [GitHub Issues](https://github.com/ricviper/VIP_Thief-FM-Translation-Converter/issues).


From Taffers, for Taffers. — Conselho dos Guardiões

**Thief Gold fan mission translation conversion tool for Thief Remastered.**

The VIP Converter is an offline Windows x64 utility that converts existing Thief Gold/NewDark FM translation ZIPs into Thief Remastered KPF packages. It converts file encodings and prepares the package; it does not create new translations, convert entire campaigns or manage in-game resource loading priority. Existing language-folder names may be normalized to the selected target profile; generic paths and binary resources are preserved.

**Two separate tools, two distinct jobs:**

- **VIP_Thief FM Translation Converter:** converts existing Thief Gold FM translations for use in Thief Remastered.
- **[Thief VIP Bridge](https://github.com/ricviper/Thief-VIP-Bridge):** a separate campaign-aware resource loading priority manager for Thief Remastered. It does not convert translations.

## Download

[Converter v0.4 community release and matching VIP Bridge downloads](https://github.com/ricviper/VIP_Thief-FM-Translation-Converter/releases/tag/v0.4.0-preview)

Extract the entire converter ZIP and run VIPConverter.cmd. Windows PowerShell 5.1 and Windows Forms are required. The interface language is independent of the translation profile.

## Why the VIP Bridge is required

The Converter creates a KPF with modinfo.json and a campaign-specific filename. It does not change the game's loading priority. [Thief VIP Bridge](https://github.com/ricviper/Thief-VIP-Bridge) detects enabled matching KPFs and promotes them when the relevant fan mission is selected. Install only one matching Bridge edition at a time, following its included installation instructions. The Steam launch option `-local` is mandatory. The Bridge requires a small local menu patch using your own game files; no original game assets are distributed.

| Translation | Bridge download | Status |
|---|---|---|
| Brazilian Portuguese | [PTBR-CDG](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v1.0/Thief_VIP_Bridge_PTBR-CDG.zip) | Stable |
| French | [FR](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_FR.zip) | Loading tested; subtitles pending |
| Italian | [IT](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_IT.zip) | Loading and maps tested; subtitles pending |
| Spanish | [ES](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_ES.zip) | Preview |
| German | [DE](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_DE.zip) | Preview |
| Russian | [RU](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_RU.zip) | Preview |
| Polish | [PL](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_PL.zip) | Preview |
| Czech | [CS](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_CS.zip) | Preview |
| Japanese | [JA](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_JA.zip) | Preview |
| Chinese | [ZH](https://github.com/ricviper/Thief-VIP-Bridge/releases/download/v0.14.0-preview/Thief_VIP_Bridge_ZH.zip) | Preview |

Other/custom prefixes require a compatible Bridge; there is no standalone Bridge download for every converter profile.

## Workflow

1. Select an existing translation ZIP (not the original campaign archive).
2. Select translation language and original language directory. Select the original installed FM ZIP/KPF for a local campaign, or enter its numeric Steam Workshop ID.
3. Set output folder, title and credits. Check the filename prefix against your Bridge edition.
4. Convert. Existing output files are not overwritten. Default STR output is UTF-8 without BOM with an encoding declaration; SUB/SRT use UTF-8 without a header. Advanced settings allow manual encoding selection. Legacy encodings cannot be reliably auto-detected; check the output in game. Use an NTFS output folder.
5. Install the matching Bridge, put the generated KPF in the game's mods folder, enable it in Extras > Mods, and select the corresponding FM.

## Compatibility and limitations

Windows GUI v0.4 approved by maintainer. Italian Golden Book Campaign loaded Italian resources and ported maps even with the base game in English. This is not yet a universal rule: language-specific folders may require matching game language. International in-mission and cinematic subtitles remain unverified; unsupported native languages and GOG require further validation. Legacy fonts are preserved and may require adaptation. See TESTS.txt for earlier synthetic/archive tests. Converter UI has nine language catalogs.

## License and credits

MIT for the project source; Go runtime remains under its own license. Third-party translations and game resources retain their respective rights. See LICENSE and GO-LICENSE.txt. STR encoding format research: https://github.com/neoru-droid/thief-remastered-ru (independent implementation).
## Community testing

Help us validate languages and campaigns worldwide. [Share test results and suggestions](https://github.com/ricviper/VIP_Thief-FM-Translation-Converter/discussions) or [report reproducible bugs](https://github.com/ricviper/VIP_Thief-FM-Translation-Converter/issues), including FM/version, game platform/version, translation and game languages, encoding settings, Bridge edition, and which resources worked (books, objectives, maps, dialogue and cinematic subtitles).

Successful tests are just as welcome as failures. Please do not upload copyrighted game assets.
