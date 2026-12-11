import React from 'react';
import Layout from '@theme/Layout';
import Link from '@docusaurus/Link';
import Heading from '@theme/Heading';
import styles from './index.module.css';

export default function Home(): JSX.Element {
  return (
    <Layout
      title="Backend Sequence Driven Architecture CLI"
      description="Scaffold and generate Shelf backend projects with BSDA CLI."
    >
      <main className={styles.hero}>
        <div className="container">
          <p className={styles.eyebrow}>DART BACKEND TOOLING</p>
          <Heading as="h1" className={styles.title}>
            Build Shelf backends with a clear starting structure.
          </Heading>
          <p className={styles.subtitle}>
            BSDA CLI scaffolds Dart Shelf backends and generates API sequences
            through the Handler → Service → Repository flow.
          </p>
          <div className={styles.actions}>
            <Link className="button button--primary button--lg" to="/docs/getting-started">
              Get started
            </Link>
            <Link className="button button--secondary button--lg" to="/docs/commands">
              Explore commands
            </Link>
          </div>
          <p className={styles.status}>
            First release: 1.0.0 · BSDA architecture and generators continue to evolve
          </p>
        </div>
      </main>
    </Layout>
  );
}
