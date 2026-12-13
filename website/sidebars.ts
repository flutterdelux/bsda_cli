import type {SidebarsConfig} from '@docusaurus/plugin-content-docs';

const sidebars: SidebarsConfig = {
  docsSidebar: [
    'getting-started',
    'architecture',
    {
      type: 'category',
      label: 'Commands',
      link: {type: 'doc', id: 'commands'},
      items: [
        'commands/create',
        'commands/gen',
        'commands/rm',
        'commands/run',
        'commands/drb',
        'commands/fix-import',
        'commands/migrate',
        'commands/seed',
        'commands/hash-password',
        'commands/serve',
        'commands/hurl',
        'commands/doctor',
        'commands/agent'
      ],
    },
    'releases',
  ],
};

export default sidebars;
