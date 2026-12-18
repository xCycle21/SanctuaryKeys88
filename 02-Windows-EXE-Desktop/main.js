const { app, BrowserWindow, session, powerSaveBlocker } = require('electron');
const path = require('path');
const APP_VERSION = (() => {
  try { return require('./package.json').version || '7.8.1'; } catch { return '7.8.1'; }
})();

// Windows & Cross-Platform Zero-Jitter Low-Latency Audio & Hardware MIDI Switches
app.commandLine.appendSwitch('autoplay-policy', 'no-user-gesture-required');
app.commandLine.appendSwitch('disable-renderer-backgrounding');
app.commandLine.appendSwitch('disable-background-timer-throttling');
app.commandLine.appendSwitch('disable-backgrounding-occluded-windows');
app.commandLine.appendSwitch('enable-features', 'WebMIDI');
// Align exact 128-sample hardware buffer with Web Audio's 128-frame render quantum (~2.67 ms @ 48 kHz, zero sub-quantum jitter)
const customBufArg = process.argv.find(a => a.startsWith('--buffer-size='));
const targetBufSize = customBufArg ? customBufArg.split('=')[1] : '128';
app.commandLine.appendSwitch('audio-buffer-size', targetBufSize);
// Optional WASAPI Exclusive Mode via --exclusive-audio flag (default uses glitch-free Windows IAudioClient3 low-latency shared mode)
if (process.platform === 'win32' && process.argv.includes('--exclusive-audio')) {
  app.commandLine.appendSwitch('enable-exclusive-audio');
}
// Keep Chromium's dedicated real-time AudioServiceOutOfProcess enabled so UI repaints never jitter audio

const ALLOWED_PERMISSIONS = new Set(['midi', 'midiSysex', 'speaker-selection', 'audioCapture']);
const APP_DIR = path.resolve(__dirname, 'app');

function isLocalAppOrigin(urlString) {
  if (!urlString) return false;
  try {
    const parsed = new URL(urlString);
    if (parsed.protocol !== 'file:') return false;
    const filePath = path.resolve(decodeURIComponent(parsed.pathname.replace(/^\/([A-Za-z]:)/, '$1')));
    return filePath === APP_DIR || filePath.startsWith(APP_DIR + path.sep);
  } catch {
    return false;
  }
}

function createWindow() {
  const defaultSession = session.defaultSession;

  // Deny all permissions except MIDI/MIDI SysEx from local app directory
  defaultSession.setPermissionRequestHandler((webContents, permission, callback) => {
    const url = webContents ? webContents.getURL() : '';
    if (isLocalAppOrigin(url) && ALLOWED_PERMISSIONS.has(permission)) {
      callback(true);
      return;
    }
    callback(false);
  });

  defaultSession.setPermissionCheckHandler((webContents, permission, requestingOrigin) => {
    const url = webContents ? webContents.getURL() : requestingOrigin;
    if (isLocalAppOrigin(url) && ALLOWED_PERMISSIONS.has(permission)) {
      return true;
    }
    return false;
  });

  // Allow only MIDI device access from local app origin
  defaultSession.setDevicePermissionHandler((details) => {
    return isLocalAppOrigin(details.origin) && details.deviceType === 'midi';
  });

  const win = new BrowserWindow({
    width: 1440,
    height: 900,
    minWidth: 960,
    minHeight: 680,
    backgroundColor: '#090d16',
    title: `Sanctuary Keys 88 v${APP_VERSION} — Worship Keys Workstation`,
    icon: path.join(__dirname, 'build', 'icon.ico'),
    autoHideMenuBar: true,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      webSecurity: true,
      allowRunningInsecureContent: false,
      webviewTag: false,
      backgroundThrottling: false
    }
  });

  // Block all external navigation and popup windows
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith('blob:') || url.startsWith('data:text/html') || isLocalAppOrigin(url)) {
      return {
        action: 'allow',
        overrideBrowserWindowOptions: {
          width: 920,
          height: 760,
          minWidth: 520,
          minHeight: 420,
          backgroundColor: '#090d16',
          autoHideMenuBar: true,
          webPreferences: {
            contextIsolation: true,
            nodeIntegration: false,
            sandbox: true,
            webSecurity: true
          }
        }
      };
    }
    return { action: 'deny' };
  });
  win.webContents.on('will-navigate', (event, navigationUrl) => {
    if (!isLocalAppOrigin(navigationUrl)) {
      event.preventDefault();
    }
  });

  win.loadFile(path.join(APP_DIR, 'index.html'));
}

app.on('web-contents-created', (_event, contents) => {
  contents.on('will-attach-webview', (event) => {
    event.preventDefault();
  });
});

app.whenReady().then(() => {
  try {
    const os = require('os');
    if (typeof os.setPriority === 'function') {
      os.setPriority(process.pid, os.constants.priority.PRIORITY_HIGH);
    }
  } catch (_) {}
  try {
    powerSaveBlocker.start('prevent-app-suspension');
  } catch (_) {}
  createWindow();
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});
