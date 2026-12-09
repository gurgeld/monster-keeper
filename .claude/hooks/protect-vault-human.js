// Blocks Claude from changing files in vault/human/ (only Daniel writes there).
// Bash commands that name vault/human are blocked too; Read, Grep and Glob still work.
let input = "";
process.stdin.on("data", (chunk) => (input += chunk));
process.stdin.on("end", () => {
  const { tool_input = {} } = JSON.parse(input);
  const target = [tool_input.file_path, tool_input.notebook_path, tool_input.command]
    .filter(Boolean)
    .join(" ")
    .replace(/\\/g, "/");
  if (/vault\/human(\/|\b)/.test(target)) {
    console.error("vault/human/ is Daniel's folder: Claude can only read it, with Read, Grep or Glob. Write notes in vault/llm/.");
    process.exit(2);
  }
});
