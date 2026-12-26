const { spawnSync } = require('node:child_process');
const { existsSync } = require('node:fs');
const path = require('node:path');

process.chdir(__dirname);
console.log('CleanFoodAI build', process.platform, process.env.VERCEL_GIT_COMMIT_SHA?.slice(0, 8) ?? 'local');
const keys = ['FIREBASE_PROJECT_ID', 'FIREBASE_API_KEY', 'FIREBASE_APP_ID', 'FIREBASE_SENDER_ID'];
const missing = keys.filter(key => !process.env[key]?.trim());
if (missing.length) throw new Error('Missing Firebase Web variables: ' + missing.join(', '));
if ((process.env.FIREBASE_EMULATOR || 'false') !== 'false') {
  throw new Error('Set FIREBASE_EMULATOR=false for Vercel');
}

function run(stage, command, args) {
  console.log('Starting:', stage);
  const result = spawnSync(command, args, { stdio: 'inherit' });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    console.error(stage, 'failed:', command, result.signal ?? result.status);
    process.exit(result.status ?? 1);
  }
}

const windows = process.platform === 'win32';
const sdk = process.env.VERCEL === '1' || !process.env.FLUTTER_ROOT
  ? path.resolve('.tooling/flutter') : path.resolve(process.env.FLUTTER_ROOT);
const bin = path.join(sdk, 'bin');
process.env.CI = 'true';
if (!windows) {
  process.env.PATH = [bin, '/usr/local/bin', '/usr/bin', '/bin', process.env.PATH].join(':');
  const packages = { bash: 'bash', git: 'git', curl: 'curl', unzip: 'unzip', find: 'findutils' };
  for (const [tool, pkg] of Object.entries(packages)) {
    if (spawnSync(tool, ['--version']).error?.code === 'ENOENT') {
      if (process.env.VERCEL !== '1') throw new Error('Install ' + pkg);
      run('install ' + tool, 'dnf', ['install', '-y', pkg]);
    }
  }
}
if (!existsSync(path.join(bin, 'flutter'))) {
  run('download Flutter', 'git', ['clone', '--depth', '1', '--branch', '3.41.9',
    'https://github.com/flutter/flutter.git', sdk]);
}
process.chdir('frontend');
function flutter(stage, args) {
  if (windows) {
    process.env.PATH = bin + ';' + process.env.PATH;
    run(stage, 'cmd.exe', ['/d', '/c', 'flutter.bat', ...args]);
  } else {
    run(stage, path.join(bin, 'flutter'), args);
  }
}
flutter('Flutter SDK', ['--version']);
flutter('dependencies', ['pub', 'get', '--enforce-lockfile']);
const defines = keys.map(key => {
  const value = process.env[key];
  if (!/^[A-Za-z0-9_.:-]+$/.test(value)) throw new Error('Invalid Firebase value for ' + key);
  return '--dart-define=' + key + '=' + value;
});
flutter('web release', ['build', 'web', '--release', '--no-pub', '--no-web-resources-cdn',
  '--dart-define=FIREBASE_EMULATOR=false', ...defines]);
