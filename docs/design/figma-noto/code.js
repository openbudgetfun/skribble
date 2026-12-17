// Desktop development plugin. Only Figma's font loader reads the installed TTF.
const notebookFont = { family: "Skribble Noto", style: "Regular" };
const roles = ["Display", "Heading", "Body", "Label", "Caption"];

function isFallback(font) {
  return font.family === "Noto Sans" && (font.style === "Regular" || font.style === "Bold");
}

function labelsIn(root) {
  const nodes = root.type === "TEXT" ? [root] :
    "findAllWithCriteria" in root ? root.findAllWithCriteria({ types: ["TEXT"] }) : [];
  return nodes.filter(node => {
    if (node.textStyleId !== "" || !isFallback(node.fontName)) return false;
    // Edit masters. An override on each instance would break inheritance.
    for (let parent = node; parent && parent.type !== "PAGE"; parent = parent.parent) {
      if (parent.type === "INSTANCE" || parent.locked) return false;
    }
    return true;
  });
}

async function libraryTargets() {
  const styles = await figma.getLocalTextStylesAsync();
  const named = roles.map(role => styles.find(s => s.name === "Skribble/" + role));
  const names = ["✨ Start here", "🎨 Foundations", "📌 Brand", "🌿 Flourishes"];
  const pages = figma.root.children;
  if (named.some(s => !s) || names.some(name => !pages.some(p => p.name === name))) {
    throw new Error("Open the skribble Notebook library or use Apply to selected labels.");
  }
  const targets = named.filter(s => isFallback(s.fontName));
  for (const page of pages) {
    if (page.name.includes("Archive")) continue;
    if (!names.includes(page.name) && !page.name.endsWith(" · Wired")) continue;
    await page.loadAsync();
    targets.push(...labelsIn(page));
  }
  return targets;
}

async function applyNoto() {
  const targets = figma.command === "notebook"
    ? await libraryTargets()
    : figma.currentPage.selection.flatMap(labelsIn);
  if (!targets.length) return "No unstyled Noto Sans labels or Notebook styles need updating.";

  // Resolve every font before the first write, including the faces being replaced.
  try {
    await figma.loadFontAsync(notebookFont);
  } catch (error) {
    throw new Error("Install SkribbleNoto-Regular.ttf, restart Figma and try again. No text changed.");
  }
  const fonts = new Map();
  for (const target of targets) fonts.set(JSON.stringify(target.fontName), target.fontName);
  for (const font of fonts.values()) await figma.loadFontAsync(font);
  for (const target of targets) target.fontName = notebookFont;
  return "Applied skribble Noto Regular to " + targets.length + " labels and styles.";
}

applyNoto().then(
  message => figma.closePlugin(message),
  error => figma.closePlugin(error.message)
);
