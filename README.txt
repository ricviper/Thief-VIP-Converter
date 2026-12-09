THIEF VIP CONVERTER v0.4 — experimental / experimental
From Taffers, for Taffers. | Conselho dos Guardioes
Windows x64: extract entire ZIP, run VIPConverter.cmd. Windows PowerShell 5.1
and Windows Forms are required (normally included in Windows). No Python needed.

PT: Arraste o ZIP da traducao e o KPF/ZIP da FM instalada para os campos.
Escolha o idioma e a pasta original da lista; confira o nome de saida.
Para Workshop, escolha Steam Workshop e informe o ID numerico.
O perfil padrao converte STR para UTF-8 sem BOM e insere/normaliza
// encoding: utf-8; SUB e SRT para UTF-8 sem cabecalho.
Em Avancado, escolha a codificacao de origem e destino se necessario.
Detectar UTF-8 primeiro usa UTF-8 valido por arquivo; senao usa a selecao.
Isso NAO identifica com certeza codificacoes antigas. Confira a leitura no jogo.
Use ZIP de uma traducao por vez. Nao use o ZIP da campanha como traducao.
Arquivos binarios sao copiados, fontes antigas geram aviso, sem remover nada.
Saida existente bloqueada: mova ou renomeie o KPF anterior antes de converter.
A Bridge requer -local e deve reconhecer o prefixo usado. Ative so uma traducao
por campanha; escolha no jogo o idioma correspondente ao diretorio de destino.
Por especificacao, PT-BR e outros idiomas fora da lista usam en.

EN: Drop translation ZIP and original FM archive into the two fields. Select
language, source folder and output. For Workshop use numeric publication ID.
Default: UTF-8 without BOM, explicit STR encoding header; SUB/SRT no header.
Advanced allows manual source/target selection and per-file UTF-8 detection.
Legacy codepages cannot be reliably auto-detected. Verify in game. One language
per input ZIP. Existing outputs are never overwritten. Legacy fonts are flagged
but preserved. No changes to Bridge or original archives. Use -local.

Tests: see TESTS.txt. Windows binary compiled; GUI and game not run here.
UTF-8 STR format independently implemented from observed format in
https://github.com/neoru-droid/thief-remastered-ru (v1.6 fm-toolkit/fm_adapter.py).
No Russian source code or game assets redistributed in app.

V0.4: visual inspirado no Seletor do Conselho, área quadrada de arrastar ZIP e interface em nove idiomas. O idioma da interface é independente do perfil da tradução. UI-Languages.json deve permanecer junto ao aplicativo. Núcleo VIPCore.exe e fontes Go preservados sem alteração. GUI Windows ainda não validada nesta revisão.
