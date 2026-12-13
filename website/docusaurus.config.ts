import type {Config} from '@docusaurus/types';
import type * as Preset from '@docusaurus/preset-classic';

const config: Config = {
  title: 'BSDA CLI',
  tagline: 'Backend Sequence Driven Architecture CLI',
  url: 'https://flutter-delux.github.io',
  baseUrl: '/bsda_cli/',
  organizationName: 'flutter-delux',
  projectName: 'bsda_cli',
  deploymentBranch: 'gh-pages',
  trailingSlash: false,
  onBrokenLinks: 'throw',
  onBrokenAnchors: 'warn',
  i18n: {
    defaultLocale: 'en',
    locales: ['en'],
  },
  presets: [
    [
      'classic',
      {
        docs: {
          routeBasePath: 'docs',
          sidebarPath: './sidebars.ts',
          showLastUpdateAuthor: true,
          showLastUpdateTime: true,
          lastVersion: '1.2.0',
          versions: {
            current: {
              label: 'dev',
              path: 'dev',
              banner: 'unreleased',
            },
            '1.2.0': {
              label: '1.2.0',
              banner: 'none',
            },
            '1.1.0': {
              label: '1.1.0',
              banner: 'unmaintained',
            },
            '1.0.0': {
              label: '1.0.0',
              banner: 'unmaintained',
            },
          },
          editUrl: 'https://github.com/flutterdelux/bsda_cli/tree/main/website/',
        },
        blog: false,
        theme: {
          customCss: './src/css/custom.css',
        },
      } satisfies Preset.Options,
    ],
  ],
  themeConfig: {
    colorMode: {
      defaultMode: 'light',
      disableSwitch: false,
      respectPrefersColorScheme: true,
    },
    navbar: {
      title: 'BSDA CLI',
      items: [
        {to: '/docs/getting-started', label: 'Docs', position: 'left'},
        {
          type: 'docsVersionDropdown',
          position: 'right',
          dropdownActiveClassDisabled: true,
        },
        {href: 'https://github.com/flutterdelux/bsda_cli', label: 'GitHub', position: 'right'},
      ],
    },
    footer: {
      style: 'dark',
      links: [
        {
          title: 'Documentation',
          items: [
            {label: 'Getting Started', to: '/docs/getting-started'},
            {label: 'Architecture', to: '/docs/architecture'},
            {label: 'Commands', to: '/docs/commands'},
            {label: 'Releases', to: '/docs/releases'},
          ],
        },
        {
          title: 'Community',
          items: [
            {label: 'GitHub Repository', href: 'https://github.com/flutterdelux/bsda_cli'},
            {label: 'Issue Tracker', href: 'https://github.com/flutterdelux/bsda_cli/issues'},
          ],
        },
      ],
      copyright: `Copyright © ${new Date().getFullYear()} Flutter Delux.`,
    },
    prism: {
      additionalLanguages: ['dart', 'bash', 'yaml', 'json'],
    },
  } satisfies Preset.ThemeConfig,
};

export default config;
