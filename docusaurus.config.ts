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
