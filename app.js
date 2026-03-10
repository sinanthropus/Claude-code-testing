// Wikipedia language codes and display names for the language selector.
// This covers major world languages. More can be added from:
// https://en.wikipedia.org/wiki/List_of_Wikipedias
const LANGUAGES = [
  { code: 'tr', name: 'Turkish' },
  { code: 'ar', name: 'Arabic' },
  { code: 'zh', name: 'Chinese' },
  { code: 'cs', name: 'Czech' },
  { code: 'da', name: 'Danish' },
  { code: 'nl', name: 'Dutch' },
  { code: 'fi', name: 'Finnish' },
  { code: 'fr', name: 'French' },
  { code: 'de', name: 'German' },
  { code: 'el', name: 'Greek' },
  { code: 'he', name: 'Hebrew' },
  { code: 'hi', name: 'Hindi' },
  { code: 'hu', name: 'Hungarian' },
  { code: 'id', name: 'Indonesian' },
  { code: 'it', name: 'Italian' },
  { code: 'ja', name: 'Japanese' },
  { code: 'ko', name: 'Korean' },
  { code: 'ms', name: 'Malay' },
  { code: 'no', name: 'Norwegian' },
  { code: 'fa', name: 'Persian' },
  { code: 'pl', name: 'Polish' },
  { code: 'pt', name: 'Portuguese' },
  { code: 'ro', name: 'Romanian' },
  { code: 'ru', name: 'Russian' },
  { code: 'es', name: 'Spanish' },
  { code: 'sv', name: 'Swedish' },
  { code: 'th', name: 'Thai' },
  { code: 'uk', name: 'Ukrainian' },
  { code: 'ur', name: 'Urdu' },
  { code: 'vi', name: 'Vietnamese' },
];

// DOM elements
const searchInput = document.getElementById('search-input');
const suggestionsEl = document.getElementById('suggestions');
const resultEl = document.getElementById('result');
const loadingEl = document.getElementById('loading');
const targetLangSelect = document.getElementById('target-lang');
const clearBtn = document.getElementById('clear-btn');

// State
let debounceTimer = null;
let activeIndex = -1;
let currentSuggestions = [];
let abortController = null;

// --- Initialization ---

function initLanguageSelector() {
  LANGUAGES.forEach(lang => {
    const opt = document.createElement('option');
    opt.value = lang.code;
    opt.textContent = `${lang.name} (${lang.code})`;
    targetLangSelect.appendChild(opt);
  });

  // Restore last-used language from localStorage
  const saved = localStorage.getItem('wiki-translator-lang');
  if (saved && LANGUAGES.some(l => l.code === saved)) {
    targetLangSelect.value = saved;
  }

  targetLangSelect.addEventListener('change', () => {
    localStorage.setItem('wiki-translator-lang', targetLangSelect.value);
  });
}

// --- Wikipedia API ---

async function fetchSuggestions(query) {
  if (abortController) abortController.abort();
  abortController = new AbortController();

  const url = new URL('https://en.wikipedia.org/w/api.php');
  url.searchParams.set('action', 'opensearch');
  url.searchParams.set('search', query);
  url.searchParams.set('limit', '6');
  url.searchParams.set('namespace', '0');
  url.searchParams.set('format', 'json');
  url.searchParams.set('origin', '*');

  const resp = await fetch(url, { signal: abortController.signal });
  const data = await resp.json();
  // opensearch returns [query, titles[], descriptions[], urls[]]
  const titles = data[1] || [];
  const descriptions = data[2] || [];
  return titles.map((title, i) => ({
    title,
    description: descriptions[i] || '',
  }));
}

async function fetchTranslation(title, targetLang) {
  const url = new URL('https://en.wikipedia.org/w/api.php');
  url.searchParams.set('action', 'query');
  url.searchParams.set('titles', title);
  url.searchParams.set('prop', 'langlinks');
  url.searchParams.set('lllang', targetLang);
  url.searchParams.set('lllimit', '1');
  url.searchParams.set('format', 'json');
  url.searchParams.set('origin', '*');

  const resp = await fetch(url);
  const data = await resp.json();

  const pages = data.query.pages;
  const pageId = Object.keys(pages)[0];

  if (pageId === '-1') {
    return { found: false, reason: 'no-article' };
  }

  const page = pages[pageId];
  const langlinks = page.langlinks;

  if (!langlinks || langlinks.length === 0) {
    return {
      found: false,
      reason: 'no-translation',
      englishTitle: page.title,
      englishUrl: `https://en.wikipedia.org/wiki/${encodeURIComponent(page.title)}`,
    };
  }

  const translated = langlinks[0]['*'];
  return {
    found: true,
    englishTitle: page.title,
    translatedTitle: translated,
    englishUrl: `https://en.wikipedia.org/wiki/${encodeURIComponent(page.title)}`,
    translatedUrl: `https://${targetLang}.wikipedia.org/wiki/${encodeURIComponent(translated)}`,
    langCode: targetLang,
  };
}

// --- UI Rendering ---

function showSuggestions(suggestions) {
  currentSuggestions = suggestions;
  activeIndex = -1;

  if (suggestions.length === 0) {
    suggestionsEl.classList.add('hidden');
    return;
  }

  suggestionsEl.innerHTML = suggestions.map((s, i) => `
    <li data-index="${i}" role="option">
      <svg class="suggestion-icon" viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2">
        <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
      </svg>
      <span class="suggestion-text">${escapeHtml(s.title)}</span>
      ${s.description ? `<span class="suggestion-desc">${escapeHtml(s.description)}</span>` : ''}
    </li>
  `).join('');

  suggestionsEl.classList.remove('hidden');

  // Add click handlers
  suggestionsEl.querySelectorAll('li').forEach(li => {
    li.addEventListener('mousedown', (e) => {
      e.preventDefault(); // Prevent blur
      const idx = parseInt(li.dataset.index);
      selectSuggestion(idx);
    });
  });
}

function hideSuggestions() {
  suggestionsEl.classList.add('hidden');
  currentSuggestions = [];
  activeIndex = -1;
}

function selectSuggestion(index) {
  const suggestion = currentSuggestions[index];
  if (!suggestion) return;
  searchInput.value = suggestion.title;
  hideSuggestions();
  updateClearButton();
  performTranslation(suggestion.title);
}

function showLoading() {
  loadingEl.classList.remove('hidden');
  resultEl.classList.add('hidden');
}

function hideLoading() {
  loadingEl.classList.add('hidden');
}

function showResult(data) {
  hideLoading();
  resultEl.classList.remove('hidden');

  const langName = LANGUAGES.find(l => l.code === targetLangSelect.value)?.name || targetLangSelect.value;

  if (data.found) {
    resultEl.innerHTML = `
      <div class="result-success">
        <div class="result-header">
          <span class="result-badge">Found</span>
        </div>
        <div class="result-english">${escapeHtml(data.englishTitle)} in ${escapeHtml(langName)}:</div>
        <div class="result-translation">${escapeHtml(data.translatedTitle)}</div>
        <div class="result-links">
          <a class="result-link" href="${escapeHtml(data.englishUrl)}" target="_blank" rel="noopener">
            <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/>
              <polyline points="15 3 21 3 21 9"/>
              <line x1="10" y1="14" x2="21" y2="3"/>
            </svg>
            <span>English Wikipedia</span>
          </a>
          <a class="result-link" href="${escapeHtml(data.translatedUrl)}" target="_blank" rel="noopener">
            <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/>
              <polyline points="15 3 21 3 21 9"/>
              <line x1="10" y1="14" x2="21" y2="3"/>
            </svg>
            <span>${escapeHtml(langName)} Wikipedia</span>
          </a>
        </div>
      </div>
    `;
  } else if (data.reason === 'no-translation') {
    resultEl.innerHTML = `
      <div class="result-none">
        <div class="result-none-icon">&#x1F50D;</div>
        <h3>No ${escapeHtml(langName)} page found</h3>
        <p>The English Wikipedia article for <strong>${escapeHtml(data.englishTitle)}</strong> exists, but no ${escapeHtml(langName)} version is available.</p>
        <a class="result-link" href="${escapeHtml(data.englishUrl)}" target="_blank" rel="noopener">
          <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/>
            <polyline points="15 3 21 3 21 9"/>
            <line x1="10" y1="14" x2="21" y2="3"/>
          </svg>
          <span>View English Wikipedia page</span>
        </a>
      </div>
    `;
  } else {
    resultEl.innerHTML = `
      <div class="result-none">
        <div class="result-none-icon">&#x2753;</div>
        <h3>No article found</h3>
        <p>No English Wikipedia article was found for that search term. Try a different spelling or term.</p>
      </div>
    `;
  }
}

function showError(message) {
  hideLoading();
  resultEl.classList.remove('hidden');
  resultEl.innerHTML = `
    <div class="result-none">
      <div class="result-none-icon">&#x26A0;</div>
      <h3>Something went wrong</h3>
      <p>${escapeHtml(message)}</p>
    </div>
  `;
}

function updateClearButton() {
  if (searchInput.value.length > 0) {
    clearBtn.classList.remove('hidden');
  } else {
    clearBtn.classList.add('hidden');
  }
}

// --- Core Logic ---

async function performTranslation(title) {
  showLoading();
  try {
    const targetLang = targetLangSelect.value;
    const data = await fetchTranslation(title, targetLang);
    showResult(data);
  } catch (err) {
    if (err.name !== 'AbortError') {
      showError('Could not reach Wikipedia. Check your connection and try again.');
    }
  }
}

// --- Event Handlers ---

searchInput.addEventListener('input', () => {
  updateClearButton();
  const query = searchInput.value.trim();

  clearTimeout(debounceTimer);

  if (query.length < 2) {
    hideSuggestions();
    return;
  }

  debounceTimer = setTimeout(async () => {
    try {
      const suggestions = await fetchSuggestions(query);
      // Only show if input hasn't changed
      if (searchInput.value.trim() === query) {
        showSuggestions(suggestions);
      }
    } catch (err) {
      if (err.name !== 'AbortError') {
        hideSuggestions();
      }
    }
  }, 250);
});

searchInput.addEventListener('keydown', (e) => {
  if (!currentSuggestions.length) {
    if (e.key === 'Enter') {
      const query = searchInput.value.trim();
      if (query) {
        hideSuggestions();
        performTranslation(query);
      }
    }
    return;
  }

  if (e.key === 'ArrowDown') {
    e.preventDefault();
    activeIndex = Math.min(activeIndex + 1, currentSuggestions.length - 1);
    updateActiveSuggestion();
  } else if (e.key === 'ArrowUp') {
    e.preventDefault();
    activeIndex = Math.max(activeIndex - 1, -1);
    updateActiveSuggestion();
  } else if (e.key === 'Enter') {
    e.preventDefault();
    if (activeIndex >= 0) {
      selectSuggestion(activeIndex);
    } else {
      const query = searchInput.value.trim();
      if (query) {
        hideSuggestions();
        performTranslation(query);
      }
    }
  } else if (e.key === 'Escape') {
    hideSuggestions();
  }
});

function updateActiveSuggestion() {
  suggestionsEl.querySelectorAll('li').forEach((li, i) => {
    li.classList.toggle('active', i === activeIndex);
  });
}

searchInput.addEventListener('blur', () => {
  // Slight delay so click handlers on suggestions fire first
  setTimeout(hideSuggestions, 150);
});

searchInput.addEventListener('focus', () => {
  if (currentSuggestions.length > 0) {
    suggestionsEl.classList.remove('hidden');
  }
});

clearBtn.addEventListener('click', () => {
  searchInput.value = '';
  updateClearButton();
  hideSuggestions();
  resultEl.classList.add('hidden');
  searchInput.focus();
});

// --- Utilities ---

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = str;
  return div.innerHTML;
}

// --- Init ---
initLanguageSelector();
searchInput.focus();
