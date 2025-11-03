'use strict';

const strapiFactory = require('@strapi/strapi');

(async () => {
  const app = await strapiFactory().load();

  const runSeed = require('../database/seeds/test-data.js');
  await runSeed({ strapi: app });

  await app.destroy();
  process.exit(0);
})();
