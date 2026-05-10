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
