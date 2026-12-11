import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const ROOT_DIR = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const SOURCE_DOCS_DIR = path.join(ROOT_DIR, 'website', 'docs');
const BUNDLE_DIR = path.join(ROOT_DIR, 'cli-doc-bundle');
const CLI_TARGET_DIR = path.join(BUNDLE_DIR, '.bsda', 'cli');

function copyDocs(srcDir, destDir, baseRelative = '') {
  fs.mkdirSync(destDir, {recursive: true});
  const collected = [];

  for (const entry of fs.readdirSync(srcDir, {withFileTypes: true})) {
    const srcPath = path.join(srcDir, entry.name);
    const destPath = path.join(destDir, entry.name);
    const relativePath = baseRelative ? `${baseRelative}/${entry.name}` : entry.name;

    if (entry.isDirectory()) {
      collected.push(...copyDocs(srcPath, destPath, relativePath));
    } else if (entry.isFile() && /\.mdx?$/.test(entry.name)) {
      let content = fs.readFileSync(srcPath, 'utf8');
      content = content.replace(/^---[\s\S]*?---\n+/, '');
      const outputPath = destPath.replace(/\.mdx$/, '.md');
      const outputRelativePath = relativePath.replace(/\.mdx$/, '.md');
      fs.writeFileSync(outputPath, `${content.trim()}\n`, 'utf8');
      collected.push(outputRelativePath);
    }
  }

  return collected;
}

if (!fs.existsSync(SOURCE_DOCS_DIR)) {
  throw new Error(`Documentation directory not found: ${SOURCE_DOCS_DIR}`);
}

fs.rmSync(BUNDLE_DIR, {recursive: true, force: true});
fs.mkdirSync(CLI_TARGET_DIR, {recursive: true});
const docs = copyDocs(SOURCE_DOCS_DIR, CLI_TARGET_DIR);
const index = `# BSDA CLI Documentation Bundle\n\nCurrent CLI documentation copied from the BSDA CLI Docusaurus source.\n\n## Documents\n${docs.map((file) => `- ${file}`).join('\n')}\n`;
fs.writeFileSync(path.join(CLI_TARGET_DIR, 'README.md'), index, 'utf8');
console.log(`Built BSDA CLI documentation bundle (${docs.length} documents).`);
