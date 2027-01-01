const vscode = require("vscode");
const { LanguageClient } = require("vscode-languageclient/node");

let client;

exports.activate = async function () {
  const command = vscode.workspace.getConfiguration("hackerscript").get("compilerPath") || "hackerc";
  client = new LanguageClient(
    "hackerscript",
    "HackerScript",
    { command, args: ["lsp"] },
    { documentSelector: [{ scheme: "file", language: "hackerscript" }] }
  );
  try {
    await client.start();
  } catch (e) {
    vscode.window.showErrorMessage(`HackerScript: nie mozna uruchomic "${command} lsp": ${e.message}`);
  }
};

exports.deactivate = () => client && client.stop();
