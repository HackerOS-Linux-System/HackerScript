# HackerScript dla VS Code

Wymaga `hackerc` w PATH (albo ustawienia `hackerscript.compilerPath`).

    cd editors/vscode
    npm install
    npx @vscode/vsce package
    code --install-extension hackerscript-0.0.1.vsix
