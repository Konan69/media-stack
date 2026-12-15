import { execFileSync } from 'node:child_process';

const env = { ...process.env, HYPERFRAMES_NO_TELEMETRY: '1' };
const items = JSON.parse(
  execFileSync('npx', ['--yes', 'hyperframes', 'catalog', '--json'], {
    encoding: 'utf8',
    env,
  })
);

const names = new Map([
  ['component', new Set()],
  ['block', new Set()],
]);

for (const { type, name, description } of items) {
  const group = names.get(type);
  if (!group || !name || !description || group.has(name)) {
    throw Error(`Check catalog entry: ${type} / ${name}`);
  }
  group.add(name);
}

for (const [type, group] of names) {
  if (!group.size) throw Error(`Missing catalog type: ${type}`);
  console.error(`${group.size} ${type}s`);
}

console.log('Type\tName\tDescription');
for (const { type, name, description } of items) {
  console.log([type, name, description.replace(/[\t\r\n]+/g, ' ')].join('\t'));
}
