# security_terminal_device.verse
Classe: `security_terminal_device` · Instância: `Verse_M29_SecurityTerminal`
Usado em: M29

## Faz
- Login no terminal (Nocturne / 953) pelo `ActivationButton`. No sucesso, toca `SequenceDevice`.
- O botão do terminal só liga depois da M27.
- Navegação por controle: `EXIT` [0], `USER ID` [1], `PASSCODE` [2], `CONFIRM` [3], depois todas as teclas (números e letras na ordem visual) e, por fim, `CLEAR`, `SPACE`, `BACKSPACE`.
