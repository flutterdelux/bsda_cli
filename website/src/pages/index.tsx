import React from 'react';
import Layout from '@theme/Layout';
import Link from '@docusaurus/Link';
import Heading from '@theme/Heading';
import styles from './index.module.css';

export default function Home(): JSX.Element {
  return (
    <Layout
      title="Backend Shelf Dart Architecture CLI"
      description="Scaffold and generate Shelf backend projects with BSDA CLI."
    >
      <main className={styles.hero}>
        <div className="container">
          <p className={styles.eyebrow}>DART BACKEND TOOLING</p>
          <Heading as="h1" className={styles.title}>
            Build Shelf backends with a clear starting structure.
          </Heading>
          <p className={styles.subtitle}>
            BSDA CLI scaffolds Dart backend workspaces and generates API versions,
            features, models, and handler-service-repository sequences.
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
            Early development · not yet published · generated architecture is evolving
          </p>
        </div>
      </main>
    </Layout>
  );
}
