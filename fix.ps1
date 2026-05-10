# ============================================================
# SENTINEL DOCS — FIX EMPTY FILES
# Run from INSIDE your sentinel-docs project root
# Usage: .\fix-empty-files.ps1
# ============================================================

Write-Host "[INIT] Writing missing file contents..." -ForegroundColor Green

# ── docusaurus.config.ts ─────────────────────────────────────
Set-Content "docusaurus.config.ts" -Encoding UTF8 @'
import {themes as prismThemes} from 'prism-react-renderer';
import type {Config} from '@docusaurus/types';
import type * as Preset from '@docusaurus/preset-classic';

const config: Config = {
  title: 'SENTINEL',
  tagline: 'MLOps pipeline sitting transparently between Prometheus and Grafana',
  favicon: 'img/favicon.ico',
  url: 'https://sentinel-mlops.dev',
  baseUrl: '/',
  organizationName: 'sujal-maheshwari2004',
  projectName: 'sentinel',
  onBrokenLinks: 'throw',
  onBrokenMarkdownLinks: 'warn',
  i18n: { defaultLocale: 'en', locales: ['en'] },
  presets: [
    [
      'classic',
      {
        docs: {
          sidebarPath: './sidebars.ts',
          editUrl: 'https://github.com/sujal-maheshwari2004/Sentinel/edit/main/docs/',
          routeBasePath: '/',
        },
        blog: false,
        theme: { customCss: './src/css/custom.css' },
      } satisfies Preset.Options,
    ],
  ],
  themeConfig: {
    colorMode: {
      defaultMode: 'dark',
      disableSwitch: true,
      respectPrefersColorScheme: false,
    },
    navbar: {
      title: '\u2593\u2592\u2591 SENTINEL \u2591\u2592\u2593',
      items: [
        { type: 'docSidebar', sidebarId: 'docsSidebar', position: 'left', label: '// DOCS' },
        { to: '/api/sentinel-config', label: '// API REF', position: 'left' },
        { to: '/models/overview',     label: '// MODELS',  position: 'left' },
        { href: 'https://github.com/sujal-maheshwari2004/Sentinel', label: '[GITHUB]', position: 'right' },
        { href: 'https://pypi.org/project/sentinel-mlops/',         label: '[PyPI]',   position: 'right' },
      ],
    },
    footer: {
      style: 'dark',
      copyright: `// SENTINEL v0.1.0 \u2014 MIT LICENSE \u2014 ${new Date().getFullYear()} \u2014 [BUILD: STABLE]`,
    },
    prism: {
      theme: prismThemes.dracula,
      darkTheme: prismThemes.dracula,
      additionalLanguages: ['bash', 'python', 'toml'],
    },
  } satisfies Preset.ThemeConfig,
};

export default config;
'@
Write-Host "[OK]   docusaurus.config.ts" -ForegroundColor Green

# ── sidebars.ts ──────────────────────────────────────────────
Set-Content "sidebars.ts" -Encoding UTF8 @'
import type {SidebarsConfig} from '@docusaurus/plugin-content-docs';

const sidebars: SidebarsConfig = {
  docsSidebar: [
    {
      type: 'category',
      label: '// GETTING STARTED',
      collapsed: false,
      items: ['intro', 'guides/installation', 'guides/quick-start'],
    },
    {
      type: 'category',
      label: '// GUIDES',
      collapsed: false,
      items: [
        'guides/configuration',
        'guides/grafana-setup',
        'guides/drift-detection',
        'guides/model-versioning',
      ],
    },
    {
      type: 'category',
      label: '// MODELS',
      collapsed: false,
      items: [
        'models/overview',
        'models/linear',
        'models/exponential-smoothing',
        'models/arima',
        'models/sgd',
        'models/custom-models',
      ],
    },
    {
      type: 'category',
      label: '// API REFERENCE',
      collapsed: false,
      items: [
        'api/sentinel-config',
        'api/watch-config',
        'api/emitted-metrics',
      ],
    },
  ],
};

export default sidebars;
'@
Write-Host "[OK]   sidebars.ts" -ForegroundColor Green

# ── src/css/custom.css ───────────────────────────────────────
Set-Content "src\css\custom.css" -Encoding UTF8 @'
@import url('https://fonts.googleapis.com/css2?family=VT323&family=Share+Tech+Mono&family=Courier+Prime:ital,wght@0,400;0,700;1,400&display=swap');

:root {
  --ifm-color-primary: #00ff41;
  --ifm-color-primary-dark: #00cc33;
  --ifm-color-primary-darker: #00b32d;
  --ifm-color-primary-darkest: #008020;
  --ifm-color-primary-light: #33ff6a;
  --ifm-color-primary-lighter: #66ff93;
  --ifm-color-primary-lightest: #99ffbc;
  --ifm-background-color: #0a0a0a;
  --ifm-background-surface-color: #0f0f0f;
  --ifm-navbar-background-color: #0a0a0a;
  --ifm-footer-background-color: #000;
  --ifm-toc-border-color: #001a0a;
  --ifm-hr-border-color: #001a0a;
  --ifm-color-content: #00cc33;
  --ifm-color-content-secondary: #008020;
  --ifm-heading-color: #00ff41;
  --ifm-link-color: #00ff41;
  --ifm-link-hover-color: #ffb000;
  --ifm-code-background: #000;
  --ifm-code-color: #00ff41;
  --ifm-code-border-radius: 0;
  --ifm-code-font-size: 85%;
  --ifm-pre-background: #000;
  --ifm-pre-border-radius: 0;
  --ifm-font-family-base: 'Share Tech Mono', 'Courier Prime', monospace;
  --ifm-font-family-monospace: 'Share Tech Mono', monospace;
  --ifm-heading-font-family: 'VT323', monospace;
  --ifm-font-size-base: 14px;
  --ifm-line-height-base: 1.8;
  --ifm-navbar-height: 52px;
  --ifm-menu-color: #008020;
  --ifm-menu-color-active: #00ff41;
  --ifm-menu-color-background-active: rgba(0, 255, 65, 0.06);
  --ifm-menu-color-background-hover: rgba(0, 255, 65, 0.04);
  --ifm-sidebar-width: 240px;
  --ifm-breadcrumb-separator-filter: none;
  --docusaurus-highlighted-code-line-bg: rgba(0, 255, 65, 0.05);
  --ifm-table-border-color: #001a0a;
  --ifm-table-head-background: #000;
  --ifm-alert-border-left-width: 3px;
}

body::after {
  content: '';
  position: fixed;
  inset: 0;
  background: repeating-linear-gradient(
    to bottom,
    transparent 0px, transparent 3px,
    rgba(0,0,0,0.12) 3px, rgba(0,0,0,0.12) 4px
  );
  pointer-events: none;
  z-index: 9999;
}

html { scroll-behavior: smooth; }

body {
  background: #0a0a0a;
  color: #00cc33;
  font-family: var(--ifm-font-family-base);
}

::selection { background: #00ff41; color: #000; }

.navbar {
  background: #0a0a0a;
  border-bottom: 1px solid #001a0a;
  padding: 0 20px;
  box-shadow: none;
}
.navbar__brand { font-family: 'VT323', monospace; font-size: 22px; color: #00ff41 !important; letter-spacing: 2px; }
.navbar__title { color: #00ff41; font-family: 'VT323', monospace; font-size: 22px; }
.navbar__link { color: #008020 !important; font-size: 12px; letter-spacing: 1px; }
.navbar__link:hover, .navbar__link--active { color: #00ff41 !important; }
.navbar__link--active { border-bottom: 1px solid #00ff41; }
.navbar__search-input { background: #000; border: 1px solid #001a0a; color: #00ff41; font-family: 'Share Tech Mono', monospace; border-radius: 0; }
.navbar__search-input::placeholder { color: #003311; }

.theme-doc-sidebar-container { border-right: 1px solid #001a0a !important; background: #0a0a0a; }
.menu__caret::before { background-color: #008020; }
.menu__link { color: #008020; font-size: 12px; border-radius: 0; letter-spacing: 0.5px; }
.menu__link:hover { background: rgba(0,255,65,0.04); color: #00ff41; }
.menu__link--active { color: #00ff41; background: rgba(0,255,65,0.06); border-left: 2px solid #00ff41; }
.menu__link--active::before { content: '\25B6 '; font-size: 10px; }
.menu__list-item-collapsible { border-radius: 0; }
.menu__list-item-collapsible:hover { background: transparent; }
.menu__list-item-collapsible .menu__link { color: #ffb000; font-family: 'VT323', monospace; font-size: 14px; letter-spacing: 2px; }
.menu__list-item-collapsible .menu__link:hover { color: #ffcc44; background: transparent; }

h1, h2, h3, h4, h5, h6 { font-family: 'VT323', monospace; color: #00ff41; letter-spacing: 1px; }
h1 { font-size: 3rem; }
h2 { font-size: 2rem; color: #ffb000; border-bottom: 1px solid #001a0a; padding-bottom: 4px; margin-top: 2rem; }
h2::before { content: '// '; color: #003311; }
h3 { font-size: 1.5rem; color: #00ff41; }
h3::before { content: '> '; color: #003311; }

p { color: #00cc33; font-size: 13px; line-height: 1.9; }
a { color: #00ff41; text-decoration: none; }
a:hover { color: #ffb000; text-decoration: none; }
strong { color: #00ff41; }
em { color: #ffb000; font-style: normal; }
hr { border-color: #001a0a; margin: 2rem 0; }

code { background: #000 !important; color: #00ff41 !important; border: 1px solid #001a0a; border-radius: 0; padding: 1px 5px; font-size: 85%; }
pre { background: #000 !important; border: 1px solid #001a0a; border-radius: 0; border-left: 3px solid #00ff41; }
pre code { color: #00ff41 !important; border: none; padding: 0; }
.theme-code-block { border-radius: 0 !important; border: 1px solid #001a0a; border-left: 3px solid #00ff41; background: #000 !important; }
.clean-btn[class*="copyButton"] { background: #000; border: 1px solid #003311; border-radius: 0; color: #008020; font-family: 'Share Tech Mono', monospace; font-size: 10px; padding: 3px 8px; }
.clean-btn[class*="copyButton"]:hover { background: rgba(0,255,65,0.08); color: #00ff41; }
[class*="codeBlockTitle"] { background: #000 !important; border-bottom: 1px solid #001a0a; color: #ffb000 !important; font-family: 'Share Tech Mono', monospace; font-size: 11px; letter-spacing: 2px; border-radius: 0; }
[class*="codeLineNumber"] { color: #002210 !important; }

table { border-collapse: collapse; width: 100%; font-size: 12px; }
thead tr { background: #000; border-bottom: 2px solid #00ff41; }
thead th { color: #ffb000; font-family: 'VT323', monospace; font-size: 15px; letter-spacing: 1px; padding: 8px 12px; text-align: left; }
tbody tr { border-bottom: 1px solid #001a0a; }
tbody tr:hover { background: rgba(0,255,65,0.03); }
tbody td { color: #00cc33; padding: 7px 12px; font-size: 12px; }

.alert { border-radius: 0; background: #000; border-left-width: 3px; }
.alert--info { border-left-color: #00ff41; color: #00cc33; }
.alert--warning { border-left-color: #ffb000; color: #ffb000; }
.alert--danger { border-left-color: #ff4444; color: #ff4444; }
.alert--success { border-left-color: #00ff99; color: #00ff99; }
.alert__heading { font-family: 'VT323', monospace; font-size: 18px; letter-spacing: 2px; }

.table-of-contents { border-left: 1px solid #001a0a; font-size: 11px; }
.table-of-contents__link { color: #004420; }
.table-of-contents__link:hover, .table-of-contents__link--active { color: #00ff41; }
.table-of-contents__link--active { border-left: 2px solid #00ff41; padding-left: 6px; }

.breadcrumbs__item { font-size: 11px; color: #003311; }
.breadcrumbs__link { color: #004420 !important; background: transparent !important; }
.breadcrumbs__link:hover { color: #00ff41 !important; }
.breadcrumbs__item--active .breadcrumbs__link { color: #00cc33 !important; }

.pagination-nav__link { border: 1px solid #001a0a; border-radius: 0; background: #000; color: #008020; transition: all 0.15s; }
.pagination-nav__link:hover { border-color: #00ff41; color: #00ff41; background: rgba(0,255,65,0.04); }
.pagination-nav__sublabel { color: #003311; font-size: 10px; letter-spacing: 2px; text-transform: uppercase; }
.pagination-nav__label { color: inherit; font-size: 13px; }
.pagination-nav__link--prev .pagination-nav__label::before { content: '\25C4 '; }
.pagination-nav__link--next .pagination-nav__label::after { content: ' \25BA'; }

.footer { background: #000; border-top: 1px solid #001a0a; color: #003311; font-size: 11px; letter-spacing: 1px; padding: 16px 0; }
.footer__copyright { color: #003311; font-size: 11px; }

[class*="lastUpdated"] { color: #003311; font-size: 11px; }
[class*="editThisPage"] a { color: #004420; font-size: 11px; }
[class*="editThisPage"] a:hover { color: #00ff41; }

.badge-info { display:inline-block; border:1px solid #00ff41; color:#00ff41; font-size:11px; padding:2px 8px; margin-right:6px; font-family:'Share Tech Mono',monospace; }
.badge-warn { display:inline-block; border:1px solid #ffb000; color:#ffb000; font-size:11px; padding:2px 8px; margin-right:6px; font-family:'Share Tech Mono',monospace; }
.badge-err  { display:inline-block; border:1px solid #ff4444; color:#ff4444; font-size:11px; padding:2px 8px; margin-right:6px; font-family:'Share Tech Mono',monospace; }
.badge-ok   { display:inline-block; border:1px solid #00ff99; color:#00ff99; font-size:11px; padding:2px 8px; margin-right:6px; font-family:'Share Tech Mono',monospace; }

.theme-back-to-top-button { background: #000; border: 1px solid #003311; border-radius: 0; color: #008020; font-family: 'Share Tech Mono', monospace; font-size: 11px; width: auto; padding: 6px 10px; bottom: 24px; right: 24px; }
.theme-back-to-top-button:hover { background: rgba(0,255,65,0.06); border-color: #00ff41; color: #00ff41; }

.markdown { max-width: 820px; }
.theme-doc-markdown { padding-bottom: 2rem; }
.tag { border-radius: 0; background: #000; border: 1px solid #001a0a; color: #008020; font-size: 10px; letter-spacing: 1px; }
.tag:hover { background: rgba(0,255,65,0.04); color: #00ff41; }
'@
Write-Host "[OK]   src/css/custom.css" -ForegroundColor Green

Write-Host ""
Write-Host "[DONE] All files written. Run 'npm run start'" -ForegroundColor Green