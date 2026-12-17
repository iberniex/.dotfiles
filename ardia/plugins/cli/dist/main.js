import { relink, status } from "ardia/programs";
var PROGRAM = "ardia", EXAMPLE = "ardia tabs", linkedPath = (current) => current.binDir ? `${current.binDir.replace(/\/+$/, "")}/${PROGRAM}` : null, failureReason = (current) => current.failed.find((entry) => entry.name === PROGRAM)?.reason ?? current.failed[0]?.reason, isLinked = (current) => current.state === "linked" && current.linked.includes(PROGRAM), canRetry = (current) => current.state === "failed" || current.state !== "linking" && !isLinked(current);
function statusMarkdown(current, problem) {
  let tryIt = ["Open a new terminal window and try:", "", "```sh", EXAMPLE, "```"], lines = [];
  if (isLinked(current)) {
    let path = linkedPath(current);
    lines.push(
      `# \`${PROGRAM}\` is on your PATH`,
      "",
      path ? `It's linked at \`${path}\`.` : "It's linked.",
      "",
      ...tryIt
    );
  } else current.state === "linking" ? lines.push(`# Putting \`${PROGRAM}\` on your PATH…`, "", "This takes a moment.") : current.state === "failed" ? lines.push(
    `# \`${PROGRAM}\` isn't on your PATH`,
    "",
    failureReason(current) ?? "Ardia couldn't link it.",
    "",
    "Fix that, then choose **Try Again**."
  ) : lines.push(
    `# \`${PROGRAM}\` isn't on your PATH yet`,
    "",
    "Ardia links it while the Command Line plugin is on. Choose **Try Again** to link it now."
  );
  return problem && lines.push("", `**Try Again didn't work:** ${problem}`), lines.join(`
`);
}
function statusMetadata(current) {
  let path = linkedPath(current), state = isLinked(current) ? { label: "Status", text: "Linked", icon: "checkmark.circle.fill", tone: "success" } : current.state === "linking" ? { label: "Status", text: "Linking…", icon: "clock" } : current.state === "failed" ? { label: "Status", text: "Failed", icon: "exclamationmark.triangle.fill", tone: "destructive" } : { label: "Status", text: "Not linked", icon: "minus.circle" };
  return [
    { label: "Command", text: PROGRAM, icon: "terminal" },
    state,
    ...isLinked(current) && path ? [{ label: "Location", text: path, icon: "folder" }] : [],
    { label: "Try", text: EXAMPLE }
  ];
}
function readStatus() {
  return status();
}
function retryLink() {
  return relink();
}

function activate() {
}
export {
  EXAMPLE,
  PROGRAM,
  activate,
  canRetry,
  isLinked,
  readStatus,
  retryLink,
  statusMarkdown,
  statusMetadata
};
