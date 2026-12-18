#!/usr/bin/env node
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { pathToFileURL } from 'node:url';

const htmlArg = process.argv[2] || '01-PWA-Web-App/index.html';
const outDir = process.argv[3] || path.join(os.tmpdir(), 'sk-shots');
const htmlPath = path.resolve(htmlArg);
const fileUrl = pathToFileURL(htmlPath).href;

fs.mkdirSync(outDir, { recursive: true });

const edgeCandidates = [
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
];
const browserBin = edgeCandidates.find((p) => fs.existsSync(p));
if (!browserBin) {
  console.error('FAIL: No Chromium/Edge binary found.');
  process.exit(1);
}

const port = 9340 + Math.floor(Math.random() * 500);
const profileDir = fs.mkdtempSync(path.join(os.tmpdir(), 'sk-smoke-profile-'));
const proc = spawn(
  browserBin,
  [
    '--headless=new',
    `--remote-debugging-port=${port}`,
    `--user-data-dir=${profileDir}`,
    '--autoplay-policy=no-user-gesture-required',
    '--hide-scrollbars',
    '--window-size=1440,900',
    'about:blank',
  ],
  { stdio: 'ignore' }
);

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const results = [];
const record = (name, ok, detail = '') => {
  results.push({ name, ok, detail });
  console.log(`${ok ? 'PASS' : 'FAIL'} [${name}]${detail ? ' ' + detail : ''}`);
};

let ws;
try {
  let tabs = [];
  for (let i = 0; i < 40; i++) {
    try {
      tabs = await (await fetch(`http://127.0.0.1:${port}/json`)).json();
      if (tabs.length) break;
    } catch (_) {}
    await sleep(250);
  }
  const pageTab = tabs.find((t) => t.type === 'page');
  if (!pageTab) throw new Error('Failed to open CDP page tab');

  ws = new WebSocket(pageTab.webSocketDebuggerUrl);
  let msgId = 0;
  const pending = new Map();
  const runtimeExceptions = [];
  const consoleErrors = [];

  ws.onmessage = (evt) => {
    const msg = JSON.parse(evt.data);
    if (msg.id && pending.has(msg.id)) {
      const { resolve, reject } = pending.get(msg.id);
      pending.delete(msg.id);
      if (msg.error) reject(new Error(msg.error.message));
      else resolve(msg.result);
      return;
    }
    if (msg.method === 'Runtime.exceptionThrown') {
      const d = msg.params.exceptionDetails;
      const text = (d.exception?.description || d.text || 'Exception').split('\n').slice(0, 3).join(' | ');
      runtimeExceptions.push(`${text} @${d.lineNumber}:${d.columnNumber}`);
    } else if (msg.method === 'Runtime.consoleAPICalled' && msg.params.type === 'error') {
      const txt = msg.params.args.map((a) => a.value || a.description || '').join(' ');
      if (!/manifest\.json|CORS|ERR_FAILED/i.test(txt)) {
        consoleErrors.push(txt.slice(0, 220));
      }
    }
  };

  await new Promise((res, rej) => {
    ws.onopen = res;
    ws.onerror = rej;
  });

  const send = (method, params = {}) =>
    new Promise((resolve, reject) => {
      const id = ++msgId;
      pending.set(id, { resolve, reject });
      ws.send(JSON.stringify({ id, method, params }));
    });

  const evalJs = async (expression) => {
    const res = await send('Runtime.evaluate', {
      expression,
      returnByValue: true,
      awaitPromise: true,
    });
    if (res.exceptionDetails) {
      throw new Error(res.exceptionDetails.exception?.description || res.exceptionDetails.text);
    }
    return res.result?.value;
  };

  await send('Runtime.enable');
  await send('Page.enable');
  await send('Emulation.setDeviceMetricsOverride', {
    width: 1440,
    height: 900,
    deviceScaleFactor: 1,
    mobile: false,
  });

  // Stub WebMIDI before document scripts run
  await send('Page.addScriptToEvaluateOnNewDocument', {
    source: `(() => {
      const fakeInput = {
        id: 'fake',
        name: 'Test Keys',
        manufacturer: 'QA',
        state: 'connected',
        connection: 'open',
        type: 'input',
        onmidimessage: null,
        addEventListener() {},
        removeEventListener() {},
        open: () => Promise.resolve(),
      };
      const fakeOutput = {
        id: 'fake-out',
        name: 'External Synth',
        manufacturer: 'QA',
        state: 'connected',
        connection: 'open',
        type: 'output',
        sent: [],
        send(data) { this.sent.push(Array.from(data)); },
        open: () => Promise.resolve(),
      };
      const fakeAccess = {
        inputs: new Map([['fake', fakeInput]]),
        outputs: new Map([['fake-out', fakeOutput]]),
        onstatechange: null,
        sysexEnabled: false,
      };
      window.__fakeMidi = fakeAccess;
      navigator.requestMIDIAccess = () => Promise.resolve(fakeAccess);
    })();`,
  });

  await send('Page.navigate', { url: fileUrl });
  await sleep(3500);

  // 1. Zero runtime exceptions on load
  record(
    '1.load_no_exceptions',
    runtimeExceptions.length === 0 && consoleErrors.length === 0,
    `exceptions=${runtimeExceptions.length} consoleErrors=${consoleErrors.length} ${runtimeExceptions.concat(consoleErrors).join('; ')}`
  );

  // 2. 88 piano keys rendered
  const keyCount = await evalJs(`document.querySelectorAll('.piano-key').length`);
  record('2.piano_88_keys', keyCount === 88, `count=${keyCount}`);

  // 3. Desktop keyboard visibility above fold
  const desktopPianoTop = await evalJs(`Math.round(document.getElementById('piano-scroll')?.getBoundingClientRect().top ?? 9999)`);
  record('3a.desktop_keyboard_visible', desktopPianoTop < 900, `pianoTop=${desktopPianoTop}px (< 900)`);

  // 4. Audio output produces signal
  const audioRes = await evalJs(`(async () => {
    if (typeof initZeroLatencyAudio === 'function' && !audioCtx) initZeroLatencyAudio();
    await audioCtx.resume();
    await new Promise(r => setTimeout(r, 200));
    const an = audioCtx.createAnalyser();
    an.fftSize = 2048;
    masterBus.connect(an);
    triggerNoteOn(60, 100);
    await new Promise(r => setTimeout(r, 250));
    const buf = new Float32Array(2048);
    an.getFloatTimeDomainData(buf);
    let peak = 0;
    for (const v of buf) peak = Math.max(peak, Math.abs(v));
    triggerNoteOff(60);
    try { masterBus.disconnect(an); } catch (_) {}
    return { state: audioCtx.state, peak: Number(peak.toFixed(4)) };
  })()`);
  record('4.audio_signal', audioRes.state === 'running' && audioRes.peak > 0.01, `state=${audioRes.state} peak=${audioRes.peak}`);

  // 5. Pointer interaction on key
  const ptrRes = await evalJs(`(async () => {
    const k = document.querySelector('[data-midi="62"]');
    if (!k) return { ok: false, reason: 'missing key 62' };
    const r = k.getBoundingClientRect();
    k.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true, pointerId: 1, clientX: r.x + 4, clientY: r.y + r.height - 10 }));
    await new Promise(r => setTimeout(r, 100));
    const active = activeVoices.has(62);
    k.dispatchEvent(new PointerEvent('pointerup', { bubbles: true, pointerId: 1 }));
    await new Promise(r => setTimeout(r, 120));
    return { ok: active };
  })()`);
  record('5.pointer_note', Boolean(ptrRes.ok), JSON.stringify(ptrRes));

  // 6. Fake WebMIDI note on/off + CC7 volume
  await sleep(300);
  const midiRes = await evalJs(`(async () => {
    const inp = window.__fakeMidi?.inputs?.get('fake');
    if (!inp || typeof inp.onmidimessage !== 'function') {
      return { ok: false, reason: 'onmidimessage not attached' };
    }
    inp.onmidimessage({ data: new Uint8Array([0x90, 64, 100]) });
    await new Promise(r => setTimeout(r, 80));
    const has64On = activeVoices.has(64);
    const statusText = document.getElementById('midi-status-text')?.textContent || '';
    inp.onmidimessage({ data: new Uint8Array([0x80, 64, 0]) });
    await new Promise(r => setTimeout(r, 180));
    const has64AfterOff = activeVoices.has(64);
    inp.onmidimessage({ data: new Uint8Array([0xB0, 7, 64]) });
    await new Promise(r => setTimeout(r, 60));
    const vol = Number(document.getElementById('master-vol-slider')?.value ?? -1);
    return {
      ok: has64On && !has64AfterOff && statusText.includes('Test Keys') && Math.abs(vol - 50) <= 2,
      has64On,
      has64AfterOff,
      statusText,
      vol
    };
  })()`);
  record('6.midi_full_handler', Boolean(midiRes.ok), JSON.stringify(midiRes));

  // 11. Live input / software monitoring, Direct Dry, & 0ms MIDI Thru pass-through
  const monRes = await evalJs(`(async () => {
    const bootIconOk = Boolean(document.querySelector('#boot-audio-btn svg.btn-ico'));
    const voiceStripOk = (document.getElementById('v76-voice-strip')?.textContent || '').includes('/ 32');

    const monBtn = document.getElementById('live-monitor-toggle');
    const modeSel = document.getElementById('live-monitor-mode');
    const inp = window.__fakeMidi?.inputs?.get('fake');
    const out = window.__fakeMidi?.outputs?.get('fake-out');
    if (!monBtn || !modeSel || !inp || !out) {
      return { ok: false, reason: 'missing live monitor or fake MIDI ports' };
    }

    monBtn.click();
    await new Promise(r => setTimeout(r, 60));
    const toggledOn = monBtn.getAttribute('aria-pressed') === 'true'
      && monBtn.classList.contains('live-mon-active')
      && liveMonitorEnabled === true;

    modeSel.value = 'dry-no-fx';
    modeSel.dispatchEvent(new Event('change', { bubbles: true }));
    await new Promise(r => setTimeout(r, 60));
    triggerNoteOn(60, 100);
    await new Promise(r => setTimeout(r, 50));
    const dryOn = directDryMode === true && activeVoices.has(60);
    triggerNoteOff(60);
    await new Promise(r => setTimeout(r, 120));

    modeSel.value = 'thru-only';
    modeSel.dispatchEvent(new Event('change', { bubbles: true }));
    await new Promise(r => setTimeout(r, 60));
    out.sent.length = 0;
    inp.onmidimessage({ data: new Uint8Array([0x90, 67, 110]) });
    await new Promise(r => setTimeout(r, 60));
    const thruOnlyOk = out.sent.some(m => m[0] === 0x90 && m[1] === 67 && m[2] === 110)
      && !activeVoices.has(67)
      && muteInternalKeys === true;
    inp.onmidimessage({ data: new Uint8Array([0x80, 67, 0]) });

    modeSel.value = 'thru-fx';
    modeSel.dispatchEvent(new Event('change', { bubbles: true }));
    await new Promise(r => setTimeout(r, 60));
    out.sent.length = 0;
    inp.onmidimessage({ data: new Uint8Array([0x90, 69, 105]) });
    await new Promise(r => setTimeout(r, 60));
    const thruFxOk = out.sent.some(m => m[0] === 0x90 && m[1] === 69 && m[2] === 105)
      && activeVoices.has(69);
    inp.onmidimessage({ data: new Uint8Array([0x80, 69, 0]) });
    await new Promise(r => setTimeout(r, 120));

    return {
      ok: bootIconOk && voiceStripOk && toggledOn && dryOn && thruOnlyOk && thruFxOk,
      bootIconOk,
      voiceStripOk,
      toggledOn,
      dryOn,
      thruOnlyOk,
      thruFxOk
    };
  })()`);
  record('11.live_monitor_and_midi_thru', Boolean(monRes.ok), JSON.stringify(monRes));

  // Capture Audio & MIDI setup modal with Live Monitor active
  await evalJs(`document.getElementById('open-audio-midi-btn')?.click();`);
  await sleep(180);
  const modalShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: false,
    clip: { x: 0, y: 0, width: 1440, height: 900, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'modal-monitor.png'), Buffer.from(modalShot.data, 'base64'));
  await evalJs(`document.getElementById('close-audio-midi-btn')?.click();`);
  await sleep(120);

  // Capture desktop dark screenshot before click sweep alters modals/state
  const deskHeight = await evalJs(`Math.min(4000, Math.max(900, document.documentElement.scrollHeight))`);
  const deskShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 1440, height: deskHeight, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'desktop.png'), Buffer.from(deskShot.data, 'base64'));

  // Capture desktop iOS Clean Light theme screenshot
  await evalJs(`document.documentElement.setAttribute('data-theme','ios-light'); document.body.setAttribute('data-theme','ios-light');`);
  await sleep(150);
  const lightShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 1440, height: deskHeight, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'light.png'), Buffer.from(lightShot.data, 'base64'));
  await evalJs(`document.documentElement.setAttribute('data-theme','ios'); document.body.setAttribute('data-theme','ios');`);
  await sleep(100);

  // 7. Click sweep over visible enabled buttons
  const excBeforeSweep = runtimeExceptions.length;
  const sweepRes = await evalJs(`(async () => {
    const btns = Array.from(document.querySelectorAll('button'));
    let clicked = 0;
    const isVisible = (el) => {
      let cur = el;
      while (cur && cur !== document.body) {
        if (cur.hasAttribute('hidden')) return false;
        const cs = getComputedStyle(cur);
        if (cs.display === 'none' || cs.visibility === 'hidden') return false;
        cur = cur.parentElement;
      }
      const r = el.getBoundingClientRect();
      return r.width > 0 && r.height > 0;
    };
    const closeOpenModals = () => {
      document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }));
      document.querySelectorAll('.modal-backdrop.open, .modal-backdrop.active, .modal-backdrop[style*="flex"]').forEach(m => {
        const closeBtn = m.querySelector('[id*="close"], .modal-close, button[aria-label*="Close"]');
        if (closeBtn) closeBtn.click();
        else m.classList.remove('open', 'active');
      });
    };
    for (const b of btns) {
      if (b.disabled) continue;
      const id = b.id || '';
      if (id === 'popout-setlist-btn' || id === 'popout-chords-btn' || /(export|save|import|load)/i.test(id)) continue;
      if (!isVisible(b)) continue;
      b.click();
      clicked++;
      await new Promise(r => setTimeout(r, 60));
      closeOpenModals();
    }
    return { clicked };
  })()`);
  const sweepExc = runtimeExceptions.length - excBeforeSweep;
  record('7.click_sweep', sweepExc === 0 && sweepRes.clicked > 10, `clicked=${sweepRes.clicked} exceptions=${sweepExc}`);

  // 8. Mobile viewport check & screenshots (fresh default mobile layout = full-view tabs on Keys)
  await evalJs(`try { localStorage.removeItem('sanctuary88_view_layout_v2'); } catch (_) {}`);
  await send('Emulation.setDeviceMetricsOverride', {
    width: 390,
    height: 844,
    deviceScaleFactor: 1,
    mobile: true,
  });
  await send('Page.reload', { ignoreCache: true });
  await sleep(3000);
  const mobMetrics = await evalJs(`({
    pianoTop: Math.round(document.getElementById('piano-scroll')?.getBoundingClientRect().top ?? 9999),
    scrollWidth: document.documentElement.scrollWidth,
    bodyHeight: Math.min(4000, Math.max(844, document.documentElement.scrollHeight)),
    viewMode: document.body.dataset.viewMode,
    activeTab: document.body.dataset.activeTab
  })`);
  record('3b.mobile_keyboard_visible', mobMetrics.pianoTop < 844 * 1.6, `pianoTop=${mobMetrics.pianoTop}px (< ${Math.round(844 * 1.6)})`);
  record('8.mobile_no_overflow', mobMetrics.scrollWidth <= 391, `scrollWidth=${mobMetrics.scrollWidth}`);

  const mobShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 390, height: mobMetrics.bodyHeight, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'mobile.png'), Buffer.from(mobShot.data, 'base64'));

  // 12a. Mobile full-view tab switching + All in 1 toggle
  const mobTabsRes = await evalJs(`(async () => {
    const isShown = (sel) => {
      const el = document.querySelector(sel);
      return Boolean(el && getComputedStyle(el).display !== 'none');
    };
    const defaultKeysOk = document.body.dataset.viewMode === 'tabs'
      && document.body.dataset.activeTab === 'keys'
      && isShown('.piano-centerpiece')
      && !isShown('.pad-card')
      && !isShown('#studio-mixer-strip');

    document.querySelector('.mobile-tab-btn[data-target="pads"]')?.click();
    await new Promise(r => setTimeout(r, 120));
    const padTop = Math.round(document.querySelector('.pad-card')?.getBoundingClientRect().top ?? 9999);
    const padsFullViewOk = !isShown('.piano-centerpiece') && isShown('.pad-card') && !isShown('.voice-card') && padTop < 480;

    return { defaultKeysOk, padsFullViewOk, padTop };
  })()`);
  const mobPadsHeight = await evalJs(`Math.min(4000, Math.max(844, document.documentElement.scrollHeight))`);
  const mobPadsShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 390, height: mobPadsHeight, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'mobile-pads.png'), Buffer.from(mobPadsShot.data, 'base64'));

  const mobAllRes = await evalJs(`(async () => {
    const isShown = (sel) => {
      const el = document.querySelector(sel);
      return Boolean(el && getComputedStyle(el).display !== 'none');
    };
    document.querySelector('.mobile-tab-btn[data-target="fx"]')?.click();
    await new Promise(r => setTimeout(r, 80));
    const fxViewOk = isShown('#studio-mixer-strip') && isShown('.fx-card') && !isShown('.pad-card') && !isShown('.piano-centerpiece');

    document.querySelector('.mobile-tab-btn[data-target="studio"]')?.click();
    await new Promise(r => setTimeout(r, 80));
    const studioViewOk = isShown('#v71-synthesia-studio') && isShown('#v73-loop-group') && !isShown('.workspace') && !isShown('.piano-centerpiece');

    document.getElementById('view-all-btn')?.click();
    await new Promise(r => setTimeout(r, 120));
    const allInOneOk = document.body.dataset.viewMode === 'all'
      && isShown('.piano-centerpiece')
      && isShown('.pad-card')
      && isShown('.voice-card')
      && isShown('.beats-card')
      && isShown('.fx-card')
      && isShown('#studio-mixer-strip')
      && document.documentElement.scrollWidth <= 391;

    return { fxViewOk, studioViewOk, allInOneOk, allScrollWidth: document.documentElement.scrollWidth };
  })()`);

  // 9. Small phone (375px) overflow check (in both All-in-1 and Tab view)
  await send('Emulation.setDeviceMetricsOverride', {
    width: 375,
    height: 812,
    deviceScaleFactor: 1,
    mobile: true,
  });
  await sleep(250);
  const smallMobMetrics = await evalJs(`({
    scrollWidth: document.documentElement.scrollWidth,
    svgIcons: document.querySelectorAll('.primary-actions svg.btn-ico').length,
    mobileTabs: document.querySelectorAll('.mobile-tab-btn').length
  })`);
  record('9.small_phone_375_no_overflow', smallMobMetrics.scrollWidth <= 376 && smallMobMetrics.svgIcons >= 5 && smallMobMetrics.mobileTabs === 5, JSON.stringify(smallMobMetrics));

  // 10. Tablet / iPad (768px) All-in-1 2-column workspace + focused single-tab toggle
  await evalJs(`try { localStorage.removeItem('sanctuary88_view_layout_v2'); } catch (_) {}`);
  await send('Emulation.setDeviceMetricsOverride', {
    width: 768,
    height: 1024,
    deviceScaleFactor: 1,
    mobile: false,
  });
  await send('Page.reload', { ignoreCache: true });
  await sleep(2500);
  const tabMetrics = await evalJs(`({
    scrollWidth: document.documentElement.scrollWidth,
    cols: getComputedStyle(document.querySelector('main.workspace')).gridTemplateColumns.split(' ').length,
    bodyHeight: Math.min(4000, Math.max(1024, document.documentElement.scrollHeight)),
    viewMode: document.body.dataset.viewMode,
    activeSegs: Array.from(document.querySelectorAll('.view-seg-btn.active')).map(b => b.textContent.trim())
  })`);
  record('10.tablet_768_layout', tabMetrics.scrollWidth <= 769 && tabMetrics.cols === 2 && tabMetrics.viewMode === 'all' && tabMetrics.activeSegs.length === 1 && tabMetrics.activeSegs[0] === 'All in 1', JSON.stringify(tabMetrics));

  const tabShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 768, height: tabMetrics.bodyHeight, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'tablet.png'), Buffer.from(tabShot.data, 'base64'));

  // 12b. Tablet focused tab toggle + return to All in 1
  const tabFocusRes = await evalJs(`(async () => {
    const isShown = (sel) => {
      const el = document.querySelector(sel);
      return Boolean(el && getComputedStyle(el).display !== 'none');
    };
    document.querySelector('.view-seg-btn[data-view-tab="pads"]')?.click();
    await new Promise(r => setTimeout(r, 120));
    const focusedPadsOk = document.body.dataset.viewMode === 'tabs'
      && isShown('.pad-card')
      && !isShown('.piano-centerpiece')
      && !isShown('.voice-card');
    return { focusedPadsOk, focusedHeight: Math.min(4000, Math.max(1024, document.documentElement.scrollHeight)) };
  })()`);
  const tabFocusShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 768, height: tabFocusRes.focusedHeight, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'tablet-focused.png'), Buffer.from(tabFocusShot.data, 'base64'));

  const tabRestoreAllOk = await evalJs(`(async () => {
    document.getElementById('view-all-btn')?.click();
    await new Promise(r => setTimeout(r, 100));
    return document.body.dataset.viewMode === 'all'
      && getComputedStyle(document.querySelector('main.workspace')).gridTemplateColumns.split(' ').length === 2;
  })()`);

  const respOk = Boolean(
    mobTabsRes.defaultKeysOk && mobTabsRes.padsFullViewOk &&
    mobAllRes.fxViewOk && mobAllRes.studioViewOk && mobAllRes.allInOneOk &&
    tabFocusRes.focusedPadsOk && tabRestoreAllOk
  );
  record('12.responsive_view_tabs_and_all_toggle', respOk, JSON.stringify({ ...mobTabsRes, ...mobAllRes, focusedPadsOk: tabFocusRes.focusedPadsOk, tabRestoreAllOk }));

  // 13. Deduplication, Synthesia Key Changer, Interactive Loop Studio & Anti-Pop Audio Engine
  await send('Emulation.setDeviceMetricsOverride', {
    width: 1440,
    height: 900,
    deviceScaleFactor: 1,
    mobile: false,
  });
  await sleep(250);
  const excBeforeStudio = runtimeExceptions.length;
  const studioTest = await evalJs(`(async () => {
    document.querySelector('.view-seg-btn[data-view-tab="studio"]')?.click();
    await new Promise(r => setTimeout(r, 150));

    const noLegacyWorkbench = !document.getElementById('v76-daw-workbench') && !document.getElementById('v72-daw-rack');
    const noDupMixerRec = !document.querySelector('.mixer-rec-group');
    const singleSynthesia = document.querySelectorAll('#v71-synthesia-studio').length === 1;
    const singleLoopStudio = document.querySelectorAll('#v73-loop-group').length === 1;

    // Synthesia key changer test
    const labelBefore = document.getElementById('v7-synth-guide-label')?.textContent || '';
    const badgeBefore = document.getElementById('v71-prac-key-badge')?.textContent || '';
    document.getElementById('v71-prac-key-up')?.click();
    await new Promise(r => setTimeout(r, 60));
    const labelAfterUp = document.getElementById('v7-synth-guide-label')?.textContent || '';
    const badgeAfterUp = document.getElementById('v71-prac-key-badge')?.textContent || '';

    const keySel = document.getElementById('v71-prac-key-select');
    if (keySel) {
      keySel.value = 'D';
      keySel.dispatchEvent(new Event('change', { bubbles: true }));
    }
    await new Promise(r => setTimeout(r, 60));
    const badgeKeyD = document.getElementById('v71-prac-key-badge')?.textContent || '';
    const keyChangedOk = (labelBefore !== labelAfterUp || badgeBefore !== badgeAfterUp) && badgeKeyD.includes('Key: D');

    // Interactive Loop Studio test (bar pill -> rec -> play notes -> stop -> overdub -> undo -> clear)
    document.querySelector('.loop-bar-pill[data-bars="2"]')?.click();
    await new Promise(r => setTimeout(r, 40));
    document.getElementById('v73-loop-rec-toggle')?.click();
    await new Promise(r => setTimeout(r, 40));
    const recStatus = document.getElementById('v73-loop-status-badge')?.textContent || '';

    // Trigger notes & drum hit to verify anti-pop paths and loop capture
    if (typeof triggerNoteOn === 'function') {
      triggerNoteOn(60, 100);
      await new Promise(r => setTimeout(r, 50));
      triggerNoteOff(60);
      triggerNoteOn(64, 96);
      await new Promise(r => setTimeout(r, 50));
      triggerNoteOff(64);
    }
    if (typeof triggerDrumHit === 'function') {
      triggerDrumHit('kick');
      triggerDrumHit('snare');
      triggerDrumHit('hat');
    }

    document.getElementById('v73-loop-rec-toggle')?.click(); // stops rec -> auto plays
    await new Promise(r => setTimeout(r, 60));
    const playStatus = document.getElementById('v73-loop-status-badge')?.textContent || '';

    document.getElementById('v73-loop-overdub-btn')?.click();
    await new Promise(r => setTimeout(r, 40));
    const overdubStatus = document.getElementById('v73-loop-status-badge')?.textContent || '';
    if (typeof triggerNoteOn === 'function') {
      triggerNoteOn(67, 92);
      await new Promise(r => setTimeout(r, 40));
      triggerNoteOff(67);
    }
    document.getElementById('v73-loop-overdub-btn')?.click();
    await new Promise(r => setTimeout(r, 50));
    const afterOverdubMeta = document.getElementById('v73-loop-meta')?.textContent || '';

    document.getElementById('v73-loop-undo-btn')?.click();
    await new Promise(r => setTimeout(r, 40));
    const afterUndoMeta = document.getElementById('v73-loop-meta')?.textContent || '';

    document.getElementById('v73-loop-clear-btn')?.click();
    await new Promise(r => setTimeout(r, 40));
    const afterClearStatus = document.getElementById('v73-loop-status-badge')?.textContent || '';

    const hasAnalyser = Boolean(window.__skMasterAnalyser && typeof window.__skMasterAnalyser.getByteTimeDomainData === 'function');
    const studioHeight = Math.min(2400, Math.max(900, document.documentElement.scrollHeight));

    return {
      noLegacyWorkbench, noDupMixerRec, singleSynthesia, singleLoopStudio,
      keyChangedOk, badgeBefore, badgeAfterUp, badgeKeyD,
      recOk: recStatus.includes('Recording') && recStatus.includes('2 bars'),
      playOk: playStatus.includes('Playing'),
      overdubOk: overdubStatus.includes('Overdubbing') && afterOverdubMeta.includes('2 layers'),
      undoOk: afterUndoMeta.includes('1 layer'),
      clearOk: afterClearStatus.includes('Ready'),
      hasAnalyser,
      studioHeight
    };
  })()`);
  const studioExc = runtimeExceptions.length - excBeforeStudio;
  const studioShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 1440, height: studioTest.studioHeight, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'desktop-studio.png'), Buffer.from(studioShot.data, 'base64'));
  const studioPass = Boolean(
    studioExc === 0 &&
    studioTest.noLegacyWorkbench &&
    studioTest.noDupMixerRec &&
    studioTest.singleSynthesia &&
    studioTest.singleLoopStudio &&
    studioTest.keyChangedOk &&
    studioTest.recOk &&
    studioTest.playOk &&
    studioTest.overdubOk &&
    studioTest.undoOk &&
    studioTest.clearOk &&
    studioTest.hasAnalyser
  );
  record('13.dedup_synthesia_key_and_loop_studio', studioPass, JSON.stringify({ ...studioTest, exc: studioExc }));

  // 14. Compact Piano + Essentials mode vs Detailed mode switch (Desktop + Mobile)
  const excBeforeCompact = runtimeExceptions.length;
  const compactDesk = await evalJs(`(async () => {
    const isShown = (sel) => {
      const el = document.querySelector(sel);
      return Boolean(el && getComputedStyle(el).display !== 'none');
    };
    document.getElementById('view-compact-btn')?.click();
    await new Promise(r => setTimeout(r, 140));
    const compactOnOk = document.body.dataset.viewMode === 'compact'
      && isShown('.piano-centerpiece')
      && isShown('#song-ribbon')
      && isShown('#compact-essentials-bar')
      && !isShown('.workspace')
      && !isShown('#studio-mixer-strip')
      && !isShown('#studio-tools');

    // Sync test: change quick voice & pad & sustain inside Compact bar
    const cv = document.getElementById('compact-voice-select');
    const va = document.getElementById('voice-a-select');
    let voiceSyncOk = false;
    if (cv && va && cv.options.length > 1) {
      cv.selectedIndex = 1;
      cv.dispatchEvent(new Event('change', { bubbles: true }));
      voiceSyncOk = va.value === cv.value;
    }
    const cSus = document.getElementById('compact-sustain-btn');
    cSus?.click();
    await new Promise(r => setTimeout(r, 40));
    const susSyncOk = Boolean(document.getElementById('sustain-hold-btn')?.classList.contains('active'));
    cSus?.click();
    await new Promise(r => setTimeout(r, 40));

    const compactHeight = Math.min(1200, Math.max(600, document.documentElement.scrollHeight));
    return { compactOnOk, voiceSyncOk, susSyncOk, compactHeight, scrollWidth: document.documentElement.scrollWidth };
  })()`);
  const compactDeskShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 1440, height: compactDesk.compactHeight, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'desktop-compact.png'), Buffer.from(compactDeskShot.data, 'base64'));

  // Switch back to Detailed view via compact-expand-btn
  const backDetailedOk = await evalJs(`(async () => {
    document.getElementById('compact-expand-btn')?.click();
    await new Promise(r => setTimeout(r, 120));
    return document.body.dataset.viewMode !== 'compact' && getComputedStyle(document.querySelector('.workspace')).display !== 'none';
  })()`);

  // Mobile 390px Compact mode check & screenshot
  await send('Emulation.setDeviceMetricsOverride', {
    width: 390,
    height: 844,
    deviceScaleFactor: 1,
    mobile: true,
  });
  await sleep(160);
  const compactMob = await evalJs(`(async () => {
    const isShown = (sel) => {
      const el = document.querySelector(sel);
      return Boolean(el && getComputedStyle(el).display !== 'none');
    };
    document.getElementById('view-compact-btn')?.click();
    await new Promise(r => setTimeout(r, 140));
    const ok = document.body.dataset.viewMode === 'compact'
      && isShown('.piano-centerpiece')
      && isShown('#compact-essentials-bar')
      && !isShown('.mobile-tabs')
      && !isShown('.workspace')
      && document.documentElement.scrollWidth <= 391;
    const h = Math.min(1400, Math.max(844, document.documentElement.scrollHeight));
    return { ok, h, scrollWidth: document.documentElement.scrollWidth };
  })()`);
  const compactMobShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: 390, height: compactMob.h, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'mobile-compact.png'), Buffer.from(compactMobShot.data, 'base64'));

  const compactExc = runtimeExceptions.length - excBeforeCompact;
  const compactPass = Boolean(
    compactExc === 0 &&
    compactDesk.compactOnOk &&
    compactDesk.voiceSyncOk &&
    compactDesk.susSyncOk &&
    compactDesk.scrollWidth <= 1441 &&
    backDetailedOk &&
    compactMob.ok
  );
  record('14.compact_piano_and_detailed_switch', compactPass, JSON.stringify({ ...compactDesk, backDetailedOk, mobOk: compactMob.ok, mobSw: compactMob.scrollWidth, exc: compactExc }));

  // 15. Top 10 Design Themes with iOS Design Language as default
  await send('Emulation.setDeviceMetricsOverride', {
    width: 1440,
    height: 900,
    deviceScaleFactor: 1,
    mobile: false,
  });
  await sleep(120);
  const excBeforeThemes = runtimeExceptions.length;
  const themeTest = await evalJs(`(async () => {
    try { localStorage.removeItem('sanctuary88_prefs_v25'); } catch (_) {}
    document.getElementById('reset-ui-btn')?.click();
    await new Promise(r => setTimeout(r, 80));
    const defaultTheme = document.documentElement.getAttribute('data-theme');
    const quickCount = document.querySelectorAll('#quick-theme-select option').length;
    const modalCount = document.querySelectorAll('#ui-theme-select option').length;
    const cardCount = document.querySelectorAll('#theme-card-grid .theme-card').length;

    const qSel = document.getElementById('quick-theme-select');
    const switched = [];
    for (const tid of ['ios-light', 'vercel', 'nord', 'sanctuary-gold', 'swiss-ivory', 'ios']) {
      if (qSel) {
        qSel.value = tid;
        qSel.dispatchEvent(new Event('change', { bubbles: true }));
      }
      await new Promise(r => setTimeout(r, 30));
      switched.push(document.documentElement.getAttribute('data-theme') === tid);
    }

    document.getElementById('open-customizer-btn')?.click();
    await new Promise(r => setTimeout(r, 380));
    const modalOpen = Boolean(document.getElementById('customizer-modal')?.classList.contains('open'));
    return {
      defaultIsIos: defaultTheme === 'ios',
      quickCount, modalCount, cardCount,
      allSwitched: switched.every(Boolean),
      modalOpen
    };
  })()`);
  const themeGalleryShot = await send('Page.captureScreenshot', {
    format: 'png',
    captureBeyondViewport: false,
    clip: { x: 0, y: 0, width: 1440, height: 900, scale: 1 },
  });
  fs.writeFileSync(path.join(outDir, 'theme-gallery.png'), Buffer.from(themeGalleryShot.data, 'base64'));
  await evalJs(`document.getElementById('close-customizer-btn')?.click();`);
  const themeExc = runtimeExceptions.length - excBeforeThemes;
  const themePass = Boolean(
    themeExc === 0 &&
    themeTest.defaultIsIos &&
    themeTest.quickCount === 10 &&
    themeTest.modalCount === 10 &&
    themeTest.cardCount === 10 &&
    themeTest.allSwitched &&
    themeTest.modalOpen
  );
  record('15.top10_themes_ios_default', themePass, JSON.stringify({ ...themeTest, exc: themeExc }));
} finally {
  if (ws) try { ws.close(); } catch (_) {}
  try { proc.kill(); } catch (_) {}
  try { fs.rmSync(profileDir, { recursive: true, force: true }); } catch (_) {}
}

const failed = results.filter((r) => !r.ok);
console.log(`\nSummary: ${results.length - failed.length}/${results.length} passed. Screenshots saved to ${outDir}`);
if (failed.length) process.exit(1);
