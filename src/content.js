const WATCH_LATER_LIST_ID = 'WL';

// How long to wait for YouTube's action menu to render before giving up
const MENU_TIMEOUT_MS = 2000;

// If YouTube hasn't removed the row by then, the removal most likely failed
const REMOVAL_TIMEOUT_MS = 5000;

// Path data prefixes of YouTube's trash-can icon (the icon set changes over time)
const TRASH_ICON_PATHS = [
  'M19 3h-4V2a1 1 0 00-1-1h-4a1 1 0 00-1 1v1H5',
  'M11 17H9V8h2v9zm4-9h-2v9h2V8zm4-4v1h-1v16H6V5H5V4h4V3h6v1h4z',
];

// Old (Polymer) and new (view-model) menu item elements
const MENU_ITEM_SELECTOR = 'ytd-menu-service-item-renderer, yt-list-item-view-model, tp-yt-paper-item';

const MENU_BUTTON_SELECTOR = '#button.ytd-menu-renderer, ytd-menu-renderer button';

const SVG_NS = 'http://www.w3.org/2000/svg';

function t(key, fallback) {
  return chrome.i18n?.getMessage(key) || fallback;
}

function isWatchLaterPage() {
  return location.pathname === '/playlist'
    && new URLSearchParams(location.search).get('list') === WATCH_LATER_LIST_ID;
}

function isTrashItem(item) {
  return Array.from(item.querySelectorAll('path')).some(path => {
    const d = path.getAttribute('d');
    return d && TRASH_ICON_PATHS.some(prefix => d.startsWith(prefix));
  });
}

function findRemoveItem() {
  // Closed menus stay in the DOM with display: none, so only look at rendered items
  return Array.from(document.querySelectorAll(MENU_ITEM_SELECTOR))
    .find(item => item.offsetParent !== null && isTrashItem(item));
}

// Resolves with the first truthy value of `check`, or null after `timeout` ms.
// Polls with setTimeout rather than requestAnimationFrame, which pauses in background tabs.
function waitFor(check, timeout, interval = 50) {
  return new Promise(resolve => {
    const start = performance.now();
    const tick = () => {
      const result = check();
      if (result) return resolve(result);
      if (performance.now() - start > timeout) return resolve(null);
      setTimeout(tick, interval);
    };
    tick();
  });
}

function closeMenu() {
  document.dispatchEvent(new KeyboardEvent('keydown', {
    key: 'Escape', code: 'Escape', keyCode: 27, bubbles: true,
  }));
}

function flagError(btn) {
  btn.classList.add('quick-delete-error');
  btn.title = t('removeFailed', 'Could not remove video. Try the ⋮ menu instead.');
  setTimeout(() => {
    btn.classList.remove('quick-delete-error');
    btn.title = t('removeButtonTitle', 'Remove from Watch later');
  }, 2500);
}

async function removeVideo(row, btn) {
  if (row.classList.contains('quick-delete-removing')) return;

  const menuButton = row.querySelector(MENU_BUTTON_SELECTOR);
  if (!menuButton) return flagError(btn);

  row.classList.add('quick-delete-removing');
  // Hides the action menu while we click through it, so it doesn't flash on screen
  document.documentElement.classList.add('quick-delete-busy');

  try {
    menuButton.click();
    const removeItem = await waitFor(findRemoveItem, MENU_TIMEOUT_MS);

    if (!removeItem) {
      closeMenu();
      row.classList.remove('quick-delete-removing');
      flagError(btn);
      return;
    }

    removeItem.click();
  } finally {
    document.documentElement.classList.remove('quick-delete-busy');
  }

  // YouTube removes the row on success; restore it if that never happens
  setTimeout(() => {
    if (row.isConnected && row.classList.contains('quick-delete-removing')) {
      row.classList.remove('quick-delete-removing');
      flagError(btn);
    }
  }, REMOVAL_TIMEOUT_MS);
}

function createIcon() {
  const svg = document.createElementNS(SVG_NS, 'svg');
  svg.setAttribute('viewBox', '0 0 24 24');
  svg.setAttribute('aria-hidden', 'true');
  svg.setAttribute('focusable', 'false');

  const path = document.createElementNS(SVG_NS, 'path');
  path.setAttribute('d', 'M6 6l12 12M18 6L6 18');
  svg.append(path);

  return svg;
}

function createButton(row) {
  const label = t('removeButtonTitle', 'Remove from Watch later');

  const btn = document.createElement('button');
  btn.type = 'button';
  btn.className = 'quick-delete-btn';
  btn.title = label;
  btn.setAttribute('aria-label', label);
  btn.append(createIcon());

  btn.addEventListener('click', (e) => {
    e.preventDefault();
    e.stopPropagation();
    removeVideo(row, btn);
  });

  return btn;
}

function injectButtons() {
  if (!isWatchLaterPage()) return;

  // YouTube recycles row elements, so check for the button itself rather than a marker class
  document.querySelectorAll('ytd-playlist-video-renderer').forEach(row => {
    if (row.querySelector('.quick-delete-btn')) return;

    const indexContainer = row.querySelector('#index-container');
    if (indexContainer) indexContainer.after(createButton(row));
  });
}

// Batch DOM mutations into at most one injection pass per frame
let injectScheduled = false;
function scheduleInject() {
  if (injectScheduled) return;
  injectScheduled = true;
  requestAnimationFrame(() => {
    injectScheduled = false;
    injectButtons();
  });
}

// YouTube is a SPA with infinite scrolling, so watch for rows being added
new MutationObserver(scheduleInject).observe(document.body, { childList: true, subtree: true });

injectButtons();
