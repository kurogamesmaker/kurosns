/* KURO SNS mobile-only chat cache.
 * Stores chat history in the device's IndexedDB, separated by signed-in user.
 * The server remains the source of truth; this cache is only for fast/offline reading.
 */
(() => {
  'use strict';

  const userAgent = String(navigator.userAgent || '');
  const mobilePlatform = /iPhone|iPad|iPod|Android|Mobile/i.test(userAgent) ||
    (navigator.platform === 'MacIntel' && Number(navigator.maxTouchPoints) > 1);
  const standalone = navigator.standalone === true ||
    !!(window.matchMedia && window.matchMedia('(display-mode: standalone)').matches);
  const mobileOnly = mobilePlatform || (standalone && Math.min(window.innerWidth || 0, window.innerHeight || 0) <= 1024);

  const DB_NAME = 'kuro-sns-mobile-chat-cache';
  const DB_VERSION = 1;
  const STORE_NAME = 'records';
  const MAX_MESSAGES_PER_THREAD = 500;
  let dbPromise = null;
  let persistRequested = false;

  function recordKey(userId, kind, scopeId) {
    return [String(userId || ''), String(kind || ''), String(scopeId || '')].join('::');
  }

  function openDatabase() {
    if (!mobileOnly || !('indexedDB' in window)) return Promise.resolve(null);
    if (dbPromise) return dbPromise;

    dbPromise = new Promise(resolve => {
      let request;
      try {
        request = window.indexedDB.open(DB_NAME, DB_VERSION);
      } catch (error) {
        console.warn('KURO SNS mobile cache is unavailable:', error);
        dbPromise = null;
        resolve(null);
        return;
      }

      request.onupgradeneeded = () => {
        const database = request.result;
        if (!database.objectStoreNames.contains(STORE_NAME)) {
          database.createObjectStore(STORE_NAME, { keyPath: 'key' });
        }
      };
      request.onsuccess = () => {
        const database = request.result;
        database.onversionchange = () => {
          try { database.close(); } catch (_) {}
          dbPromise = null;
        };
        if (!persistRequested && navigator.storage && typeof navigator.storage.persist === 'function') {
          persistRequested = true;
          navigator.storage.persist().catch(() => false);
        }
        resolve(database);
      };
      request.onerror = () => {
        console.warn('KURO SNS mobile cache could not open IndexedDB:', request.error);
        dbPromise = null;
        resolve(null);
      };
      request.onblocked = () => {
        console.warn('KURO SNS mobile cache upgrade is blocked by another tab.');
        resolve(null);
      };
    });
    return dbPromise;
  }

  async function read(options) {
    if (!mobileOnly || !options || !options.userId) return null;
    const database = await openDatabase();
    if (!database) return null;

    return new Promise(resolve => {
      let transaction;
      try {
        transaction = database.transaction(STORE_NAME, 'readonly');
        const request = transaction.objectStore(STORE_NAME).get(
          recordKey(options.userId, options.kind, options.scopeId)
        );
        request.onsuccess = () => resolve(request.result || null);
        request.onerror = () => resolve(null);
        transaction.onerror = () => resolve(null);
        transaction.onabort = () => resolve(null);
      } catch (error) {
        console.warn('KURO SNS mobile cache read failed:', error);
        resolve(null);
      }
    });
  }

  async function write(options) {
    if (!mobileOnly || !options || !options.userId) return false;
    const database = await openDatabase();
    if (!database) return false;

    const items = Array.isArray(options.items) ? options.items.slice(-MAX_MESSAGES_PER_THREAD) : [];
    const record = {
      key: recordKey(options.userId, options.kind, options.scopeId),
      userId: String(options.userId),
      kind: String(options.kind || ''),
      scopeId: String(options.scopeId || ''),
      items,
      next: options.next == null ? null : options.next,
      metadata: options.metadata && typeof options.metadata === 'object' ? options.metadata : {},
      savedAt: Date.now()
    };

    return new Promise(resolve => {
      let transaction;
      try {
        transaction = database.transaction(STORE_NAME, 'readwrite');
        transaction.objectStore(STORE_NAME).put(record);
        transaction.oncomplete = () => resolve(true);
        transaction.onerror = () => resolve(false);
        transaction.onabort = () => resolve(false);
      } catch (error) {
        console.warn('KURO SNS mobile cache write failed:', error);
        resolve(false);
      }
    });
  }

  function responseItems(response) {
    if (Array.isArray(response)) return response;
    return response && Array.isArray(response.items) ? response.items : [];
  }

  async function mergeAndWrite(options, response) {
    const previous = await read(options);
    const merged = new Map();
    (previous && Array.isArray(previous.items) ? previous.items : []).forEach(item => {
      if (item && item.id != null) merged.set(String(item.id), item);
    });
    responseItems(response).forEach(item => {
      if (item && item.id != null) merged.set(String(item.id), item);
    });

    const items = [...merged.values()]
      .sort((a, b) => (Number(a.ts) || 0) - (Number(b.ts) || 0) || String(a.id).localeCompare(String(b.id)))
      .slice(-MAX_MESSAGES_PER_THREAD);
    const next = response && !Array.isArray(response) && Object.prototype.hasOwnProperty.call(response, 'next')
      ? response.next
      : previous && previous.next != null ? previous.next : null;
    const changed = JSON.stringify(items) !== JSON.stringify(previous && previous.items || []) ||
      String(next || '') !== String(previous && previous.next || '');

    await write({ ...options, items, next });
    return { changed, items, next };
  }

  async function request(options) {
    if (!options || typeof options.fetchPage !== 'function') {
      throw new TypeError('A chat cache request requires fetchPage().');
    }
    if (!mobileOnly || !options.userId) return options.fetchPage();

    const canUseFirstPageCache = !options.cursor && options.forceNetwork !== true;
    const cached = canUseFirstPageCache ? await read(options) : null;
    if (cached && Array.isArray(cached.items) && cached.items.length) {
      // Paint the cached thread immediately; refresh it in the background.
      Promise.resolve().then(async () => {
        try {
          const fresh = await options.fetchPage();
          const result = await mergeAndWrite(options, fresh);
          if (result.changed && typeof options.onRefresh === 'function') {
            options.onRefresh(fresh);
          }
        } catch (error) {
          console.info('KURO SNS mobile chat remains available from its local cache:', error);
        }
      });
      return { items: cached.items, next: cached.next == null ? null : cached.next, fromCache: true };
    }

    const response = await options.fetchPage();
    await mergeAndWrite(options, response);
    return response;
  }

  window.KuroMobileChatCache = Object.freeze({
    mobileOnly,
    read,
    write,
    request
  });
})();
