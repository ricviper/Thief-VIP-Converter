Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression.FileSystem
[Windows.Forms.Application]::EnableVisualStyles()
$root=$PSScriptRoot
$ui=Get-Content -LiteralPath (Join-Path $root 'UI-Languages.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$script:locale='pt'
$script:statusKey='select'
function T($key){$ui.($script:locale).$key}
$bg=[Drawing.ColorTranslator]::FromHtml('#100F0D'); $panel=[Drawing.ColorTranslator]::FromHtml('#161511'); $gold=[Drawing.ColorTranslator]::FromHtml('#C9A758'); $fg=[Drawing.ColorTranslator]::FromHtml('#E7D9B6'); $muted=[Drawing.ColorTranslator]::FromHtml('#B8AA8A'); $edge=[Drawing.ColorTranslator]::FromHtml('#96783C')
$f=New-Object Windows.Forms.Form
$f.Text='Thief VIP Converter v0.4 | From Taffers, for Taffers'
$f.ClientSize=New-Object Drawing.Size(960,740); $f.StartPosition='CenterScreen'; $f.FormBorderStyle='FixedDialog'; $f.MaximizeBox=$false; $f.AutoScaleMode='Dpi'; $f.AutoScroll=$true
$f.Font=New-Object Drawing.Font('Segoe UI',10);$f.BackColor=$bg;$f.ForeColor=$fg
function Label($t,$x,$y,$w=220,$h=26){$l=New-Object Windows.Forms.Label;$l.Text=$t;$l.SetBounds($x,$y,$w,$h);$l.ForeColor=$fg;$f.Controls.Add($l);return $l}
function Field($y,$v=''){$c=New-Object Windows.Forms.TextBox;$c.SetBounds(500,$y,385,27);$c.Text=$v;$c.BackColor=$panel;$c.ForeColor=$fg;$c.BorderStyle='FixedSingle';$f.Controls.Add($c);return $c}
function Combo($y,$items){$c=New-Object Windows.Forms.ComboBox;$c.DropDownStyle='DropDownList';$c.SetBounds(500,$y,385,28);$c.BackColor=$panel;$c.ForeColor=$fg;$c.FlatStyle='Flat';$c.Items.AddRange([object[]]$items);$c.SelectedIndex=0;$f.Controls.Add($c);return $c}
function Button($t,$x,$y,$w){$b=New-Object Windows.Forms.Button;$b.Text=$t;$b.SetBounds($x,$y,$w,34);$b.FlatStyle='Flat';$b.FlatAppearance.BorderColor=$edge;$b.BackColor=[Drawing.ColorTranslator]::FromHtml('#29241B');$b.ForeColor=$fg;$f.Controls.Add($b);return $b}
function Drop($c,$filter){$c.AllowDrop=$true;$c.Tag=$filter;$c.Add_DragEnter({param($sender,$e) if($e.Data.GetDataPresent([Windows.Forms.DataFormats]::FileDrop)){$e.Effect='Copy'}});$c.Add_DragDrop({param($sender,$e) $files=$e.Data.GetData([Windows.Forms.DataFormats]::FileDrop);if($files.Count -eq 1 -and [IO.File]::Exists($files[0]) -and $files[0] -match $sender.Tag){$sender.Text=$files[0]}})}
$profiles=@(
@('English / Inglês','english','en','EN','cp1252'),@('Español / Espanhol','spanish','es','ES','cp850'),@('Français / Francês','french','fr','FR','cp850'),@('Deutsch / Alemão','german','de','DE','cp850'),@('Italiano','italian','it','IT','cp1252'),@('日本語 / Japonês','japanese','ja','JA','cp932'),@('简体中文 / Chinese simplified','chinese','zh-Hans','ZH-Hans','gbk'),@('繁體中文 / Chinese traditional','chinese','zh-Hant','ZH-Hant','big5'),@('Português brasileiro','portuguese','en','PTBR-CDG','cp1252'),@('Русский / Russo','russian','en','RU','cp1251'),@('Polski','polish','en','PL','cp1250'),@('Čeština','czech','en','CS','cp1250'),@('Other / Outro','','en','CUSTOM','utf8'))
$encs=@('utf8','cp1251','cp866','cp850','cp437','cp852','cp1250','cp1252','cp1253','cp1254','cp1255','cp1256','cp1257','cp1258','cp932','gbk','big5','cp949','cp874')
$brand=Label 'CONSELHO DOS GUARDIÕES' 24 18 590 36;$brand.Font=New-Object Drawing.Font('Segoe UI',23,[Drawing.FontStyle]::Bold);$brand.ForeColor=$gold
$app=Label 'THIEF VIP CONVERTER  /  v0.4' 26 58 600 30;$app.Font=New-Object Drawing.Font('Segoe UI',16);$app.ForeColor=$gold
$sub=Label '' 27 91 610 28;$sub.ForeColor=$muted
$uiLabel=Label '' 700 17 230 24;$uiLabel.ForeColor=$muted
$uiLang=New-Object Windows.Forms.ComboBox;$uiLang.DropDownStyle='DropDownList';$uiLang.SetBounds(700,44,232,30);$uiLang.BackColor=$panel;$uiLang.ForeColor=$fg;$uiLang.FlatStyle='Flat';$uiLang.Items.AddRange([object[]]@('Português brasileiro','English','Español','Français','Deutsch','Italiano','日本語','简体中文','繁體中文'));$uiLang.SelectedIndex=0;$f.Controls.Add($uiLang)
$uiCodes=@('pt','en','es','fr','de','it','ja','zh-Hans','zh-Hant')
$dropBox=New-Object Windows.Forms.Panel;$dropBox.SetBounds(27,132,230,230);$dropBox.BackColor=$panel;$dropBox.AllowDrop=$true;$dropBox.Cursor=[Windows.Forms.Cursors]::Hand;$f.Controls.Add($dropBox)
$dropBox.Add_Paint({param($sender,$e) $pen=New-Object Drawing.Pen($edge,2);$pen.DashStyle='Dash';try{$e.Graphics.DrawRectangle($pen,2,2,$sender.Width-5,$sender.Height-5)}finally{$pen.Dispose()}})
$dropIcon=New-Object Windows.Forms.Label;$dropIcon.Text='⇩';$dropIcon.Font=New-Object Drawing.Font('Segoe UI Symbol',44);$dropIcon.ForeColor=$gold;$dropIcon.TextAlign='MiddleCenter';$dropIcon.SetBounds(12,15,206,76);$dropBox.Controls.Add($dropIcon)
$dropTitle=New-Object Windows.Forms.Label;$dropTitle.Font=New-Object Drawing.Font('Segoe UI',11,[Drawing.FontStyle]::Bold);$dropTitle.ForeColor=$gold;$dropTitle.TextAlign='MiddleCenter';$dropTitle.SetBounds(14,95,202,55);$dropBox.Controls.Add($dropTitle)
$dropHint=New-Object Windows.Forms.Label;$dropHint.ForeColor=$muted;$dropHint.TextAlign='MiddleCenter';$dropHint.SetBounds(14,151,202,61);$dropBox.Controls.Add($dropHint)
$in=Field 370;$in.SetBounds(27,374,230,27);$in.ReadOnly=$true;Drop $in '\.zip$'
$browse=Button '…' 27 409 230
foreach($control in @($dropBox,$dropIcon,$dropTitle,$dropHint)){$control.AllowDrop=$true;$control.Add_Click({$browse.PerformClick()});$control.Add_DragEnter({param($sender,$e) if($e.Data.GetDataPresent([Windows.Forms.DataFormats]::FileDrop)){$e.Effect='Copy'}});$control.Add_DragDrop({param($sender,$e) $files=$e.Data.GetData([Windows.Forms.DataFormats]::FileDrop);if($files.Count -eq 1 -and [IO.File]::Exists($files[0]) -and $files[0] -match '\.zip$'){$in.Text=$files[0]}})}
$lLang=Label '' 283 133 211;$lang=Combo 130 ($profiles|ForEach-Object {$_[0]})
$lFolder=Label '' 283 174 211;$folder=Combo 171 @('english');$folder.Enabled=$false
$lMode=Label '' 283 215 211;$mode=Combo 212 @('Standalone FM','Steam Workshop')
$lFM=Label '' 283 256 211;$fm=Field 253;Drop $fm '\.(zip|kpf)$';$pick=Button '…' 891 249 42
$lOut=Label '' 283 297 211;$out=Field 294;$out.ReadOnly=$true;$ob=Button '…' 891 290 42
$lTitle=Label '' 283 338 211;$title=Field 335
$lAuthor=Label '' 283 379 211;$author=Field 376
$adv=New-Object Windows.Forms.CheckBox;$adv.SetBounds(283,417,550,28);$adv.ForeColor=$gold;$f.Controls.Add($adv)
$advanced=@();$lSrc=Label '' 283 459 211;$advanced+=$lSrc;$src=Combo 456 $encs;$advanced+=$src
$auto=New-Object Windows.Forms.CheckBox;$auto.Checked=$true;$auto.SetBounds(500,486,430,26);$f.Controls.Add($auto);$advanced+=$auto
$lDest=Label '' 283 521 211;$advanced+=$lDest;$dest=Combo 518 ($encs+@('preserve'));$advanced+=$dest
$lPrefix=Label '' 283 560 211;$advanced+=$lPrefix;$prefix=Field 557 'EN';$advanced+=$prefix
foreach($c in $advanced){$c.Visible=$false};$adv.Add_CheckedChanged({foreach($c in $advanced){$c.Visible=$adv.Checked}})
$preview=Label '' 27 595 906 30;$preview.Font=New-Object Drawing.Font('Segoe UI',12,[Drawing.FontStyle]::Bold);$preview.ForeColor=$gold
$note=Label '' 27 628 906 25;$note.ForeColor=$muted
$run=Button '' 500 657 245;$run.BackColor=[Drawing.ColorTranslator]::FromHtml('#96783C');$run.ForeColor=$bg;$run.Font=New-Object Drawing.Font('Segoe UI',11,[Drawing.FontStyle]::Bold)
$open=Button '' 754 657 179
$status=Label '' 27 700 906 29;$status.ForeColor=$muted
function SetStatus($key){$script:statusKey=$key;$status.Text=(T $key)}
function ApplyUI {
 $script:locale=$uiCodes[$uiLang.SelectedIndex];$uiLabel.Text=(T 'uiLanguage');$sub.Text=(T 'subtitle');$dropTitle.Text=(T 'dropTitle');$dropHint.Text=(T 'dropHint');$browse.Text='ZIP…'
 $lLang.Text=(T 'translationLanguage');$lFolder.Text=(T 'originalFolder');$lMode.Text=(T 'source');$lFM.Text=if($mode.SelectedIndex -eq 0){T 'fm'}else{T 'fmId'};$lOut.Text=(T 'output');$lTitle.Text=(T 'title');$lAuthor.Text=(T 'author');$adv.Text=(T 'advanced');$lSrc.Text=(T 'sourceEncoding');$auto.Text=(T 'auto');$lDest.Text=(T 'targetEncoding');$lPrefix.Text=(T 'prefix');$note.Text=(T 'note');$run.Text=(T 'convert');$open.Text=(T 'open');$status.Text=(T $script:statusKey)
 $script:changingUI=$true;try{$idx=$mode.SelectedIndex;$mode.Items[0]=(T 'standalone');$mode.Items[1]=(T 'workshop');$mode.SelectedIndex=$idx}finally{$script:changingUI=$false};Preview
}
function Preview {$id=$fm.Text;if($mode.SelectedIndex -eq 0){$id=[IO.Path]::GetFileNameWithoutExtension($id).Replace('.','_')};$p=$profiles[$lang.SelectedIndex];$preview.Text=(T 'preview')+': '+$prefix.Text+'_'+$id+'.kpf  |  '+(T 'folder')+': '+$p[2]}
function ApplyProfile {$p=$profiles[$lang.SelectedIndex];$prefix.Text=$p[3];$src.SelectedItem=$p[4];$dest.SelectedItem='utf8';$title.Text=$p[0]+' translation';foreach($item in $folder.Items){if($item -ieq $p[1] -or $item -ceq $p[2]){$folder.SelectedItem=$item;break}};Preview}
$in.Add_TextChanged({try{$z=[IO.Compression.ZipFile]::OpenRead($in.Text);try{$dirs=@($z.Entries|ForEach-Object {if($_.FullName -match '^(?:books|strings|subtitles|intrface(?:/miss[^/]+)?)/([^/]+)/[^/]+$'){$Matches[1]}}|Sort-Object -Unique)}finally{$z.Dispose()};if(!$dirs.Count){throw (T 'noFolder')};$folder.Items.Clear();$folder.Items.AddRange([object[]]$dirs);$folder.SelectedIndex=0;$folder.Enabled=$true;$out.Text=[IO.Path]::GetDirectoryName($in.Text);for($i=0;$i -lt $profiles.Count;$i++){if($dirs -icontains $profiles[$i][1] -and $profiles[$i][1] -ne 'chinese'){$lang.SelectedIndex=$i;break}};ApplyProfile;SetStatus 'loaded'}catch{$script:statusKey='error';$status.Text=$_.Exception.Message}})
$browse.Add_Click({$d=New-Object Windows.Forms.OpenFileDialog;$d.Filter='ZIP (*.zip)|*.zip';if($d.ShowDialog() -eq 'OK'){$in.Text=$d.FileName}})
$pick.Add_Click({$d=New-Object Windows.Forms.OpenFileDialog;$d.Filter='FM (*.zip;*.kpf)|*.zip;*.kpf';if($d.ShowDialog() -eq 'OK'){$fm.Text=$d.FileName}})
$ob.Add_Click({$d=New-Object Windows.Forms.FolderBrowserDialog;if($d.ShowDialog() -eq 'OK'){$out.Text=$d.SelectedPath}})
$open.Add_Click({if([IO.Directory]::Exists($out.Text)){Invoke-Item -LiteralPath $out.Text}})
$lang.Add_SelectedIndexChanged({ApplyProfile});$fm.Add_TextChanged({Preview});$prefix.Add_TextChanged({Preview});$mode.Add_SelectedIndexChanged({if($script:changingUI){return};$pick.Enabled=($mode.SelectedIndex -eq 0);$lFM.Text=if($mode.SelectedIndex -eq 0){T 'fm'}else{T 'fmId'};$fm.Text='';Preview})
$run.Add_Click({try{if(!$in.Text -or !$fm.Text -or !$out.Text -or !$folder.Text){throw (T 'missing')};if($mode.SelectedIndex -eq 0 -and ![IO.File]::Exists($fm.Text)){throw (T 'noFM')};$p=$profiles[$lang.SelectedIndex];$m=@('manual','workshop')[$mode.SelectedIndex];$encoding=$src.Text;if($auto.Checked){$encoding='auto:'+$encoding};$args2=@($in.Text,$m,$fm.Text,$prefix.Text,$encoding,$dest.Text,$p[2],$folder.Text,$title.Text,$author.Text,'1.0','Translation for Thief Remastered',$out.Text);if(!$args2[9]){$args2[9]=' '};$run.Enabled=$false;SetStatus 'converting';$f.Refresh();$result=& "$root\VIPCore.exe" @args2 2>&1;$code=$LASTEXITCODE;if($code -eq 0){SetStatus 'created'}else{SetStatus 'failed'};[Windows.Forms.MessageBox]::Show(($result|Out-String),$status.Text)|Out-Null}catch{[Windows.Forms.MessageBox]::Show($_.Exception.Message,(T 'error'))|Out-Null}finally{$run.Enabled=$true}})
$uiLang.Add_SelectedIndexChanged({ApplyUI})
ApplyProfile
ApplyUI
[void]$f.ShowDialog()
