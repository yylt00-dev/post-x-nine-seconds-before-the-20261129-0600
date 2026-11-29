// Entry program for make.fun's "Nine seconds before the deadline" bounty
// (post-x-nine-seconds-before-the-20261129-0600). Node 22, standard library
// only. It copies POST.json from the repository root to /output/POST.json,
// where the gate reads it. That is all the program has to do: the entry is
// the post itself - a 9-second video about the final seconds before a
// contest closes, posted natively on X from a public account, ending with
// make.fun's referral end card carrying our referral code. The house reads
// the post's views and interactions from X; nothing this program writes
// about the post is scored.
//
// POST.json still holds a placeholder address: replace it with the real
// post's address (https://x.com/<handle>/status/<id>) before submitting.
//
// Outside the grader's container, MAKEFUN_BOT_DIR and MAKEFUN_OUTPUT_DIR
// stand in for /bot and /output:
//   mkdir -p out && MAKEFUN_BOT_DIR=. MAKEFUN_OUTPUT_DIR=out node main.ts

import { copyFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';

const BOT_DIR = process.env.MAKEFUN_BOT_DIR ?? '/bot';
const OUTPUT_DIR = process.env.MAKEFUN_OUTPUT_DIR ?? '/output';

mkdirSync(OUTPUT_DIR, { recursive: true });
try {
  copyFileSync(join(BOT_DIR, 'POST.json'), join(OUTPUT_DIR, 'POST.json'));
} catch (err) {
  console.error(`POST.json could not be copied from ${BOT_DIR}: ${(err as Error).message}`);
  process.exit(1);
}
