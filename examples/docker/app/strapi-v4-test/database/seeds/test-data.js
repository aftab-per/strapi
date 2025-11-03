'use strict';

module.exports = async ({ strapi }) => {
  console.log('Seeding test data...');

  const formatDate = (d) => {
    const pad = (n) => String(n).padStart(2, '0');
    const Y = d.getUTCFullYear();
    const M = pad(d.getUTCMonth() + 1);
    const D = pad(d.getUTCDate());
    return `${Y}-${M}-${D}`;
  };
  const formatDateTime = (d) => {
    const pad = (n) => String(n).padStart(2, '0');
    const Y = d.getUTCFullYear();
    const M = pad(d.getUTCMonth() + 1);
    const D = pad(d.getUTCDate());
    const h = pad(d.getUTCHours());
    const m = pad(d.getUTCMinutes());
    const s = pad(d.getUTCSeconds());
    return `${Y}-${M}-${D} ${h}:${m}:${s}`; // MySQL/MariaDB friendly
  };

  const camelToSnake = (str) => str.replace(/([a-z0-9])([A-Z])/g, '$1_$2').toLowerCase();
  const forceInsert = async (uid, data) => {
    const model = strapi.getModel(uid);
    const table = model.collectionName;
    const attrs = model.attributes || {};
    const insert = {};
    for (const [key, value] of Object.entries(data)) {
      if (!attrs[key]) continue; // skip unknown fields like labels
      const type = attrs[key].type;
      if (['relation', 'component', 'dynamiczone', 'media'].includes(type)) continue;
      if (type === 'json') {
        insert[camelToSnake(key)] = JSON.stringify(value);
      } else if (type === 'datetime') {
        insert[camelToSnake(key)] =
          typeof value === 'string' ? value : formatDateTime(new Date(value));
      } else if (type === 'date') {
        insert[camelToSnake(key)] = typeof value === 'string' ? value : formatDate(new Date(value));
      } else {
        insert[camelToSnake(key)] = value;
      }
    }
    // Support draft/publish column if provided in data
    if (
      model.options &&
      model.options.draftAndPublish &&
      Object.prototype.hasOwnProperty.call(data, 'publishedAt')
    ) {
      // Always normalize to DB-friendly datetime string
      insert['published_at'] = formatDateTime(new Date(data.publishedAt));
    }
    try {
      await strapi.db.connection(table).insert(insert);
      return true;
    } catch (e) {
      console.log(`Raw insert failed for ${uid}: ${e?.message || e}`);
      return false;
    }
  };

  // Helper to create records with good data
  const createGoodRecord = (prefix, index) => ({
    stringField: `${prefix} ${index}`,
    textField: `This is text content for ${prefix} ${index}`,
    richText: `<p>Rich text for ${prefix} ${index}</p>`,
    integerField: index,
    bigintegerField: String(index * 1000000000),
    decimalField: Number((index + 0.5).toFixed(2)),
    floatField: Number((index * 1.23).toFixed(2)),
    booleanField: index % 2 === 0,
    dateField: formatDate(new Date(`2024-01-${String(index).padStart(2, '0')}`)),
    datetimeField: formatDateTime(
      new Date(`2024-01-${String(index).padStart(2, '0')}T12:00:00.000Z`)
    ),
    timeField: '12:00:00',
    emailField: `${prefix}${index}@example.com`,
    passwordField: 'Test123!',
    jsonField: { count: index, data: [1, 2, 3] },
    enumerationField: index % 2 === 0 ? 'one' : 'two',
  });

  // Helper to create bad records (labels are for logs only, not persisted)
  const createBadRecords = () => [
    { enumerationField: 'invalid-value', __label: 'Invalid enum value' },
    { stringField: '', __label: 'Empty required string' },
    { integerField: -999999999, __label: 'Negative out of range integer' },
    { decimalField: 99999999.99, __label: 'Decimal very large' },
    { floatField: -1e308, __label: 'Very large negative float' },
  ];

  // Helper to create relation records
  const createRelationRecord = (prefix, index, allBasicLive) => ({
    name: `${prefix} ${index}`,
    oneToOneBasic: index < allBasicLive?.length ? allBasicLive[index].id : null,
    oneToManyBasics:
      index < allBasicLive?.length ? allBasicLive.slice(index, index + 2).map((b) => b.id) : [],
    manyToOneBasic: index < allBasicLive?.length ? allBasicLive[0].id : null,
    manyToManyBasics: index < allBasicLive?.length ? allBasicLive.slice(0, 3).map((b) => b.id) : [],
    simpleInfo: {
      title: `Info ${index}`,
      description: `Description for ${prefix} ${index}`,
      count: index,
      active: true,
    },
    content: [
      {
        __component: 'shared.simple-info',
        title: `Dynamic ${index}-1`,
        description: 'Component in dynamic zone',
        count: index,
        active: true,
      },
      {
        __component: 'shared.image-block',
        alt: `Image ${index}`,
        url: `https://example.com/${index}.jpg`,
        caption: `Caption ${index}`,
        width: 800,
        height: 600,
      },
    ],
  });

  try {
    // Create bad data records first (only a few)
    const badRecords = createBadRecords();
    console.log(`Force-inserting ${badRecords.length} bad records...`);
    for (const bad of badRecords) {
      await forceInsert('api::basic-live.basic-live', bad);
    }

    // Create good basic-live records (20 total)
    const liveIds = [];
    console.log('Force-inserting 20 basic-live records...');
    for (let i = 1; i <= 20; i++) {
      const data = { ...createGoodRecord('Normal data', i) };
      const ok = await forceInsert('api::basic-live.basic-live', data);
      if (ok) {
        try {
          const created = await strapi.db.query('api::basic-live.basic-live').findMany({
            orderBy: { id: 'desc' },
            limit: 1,
          });
          if (created && created[0]) liveIds.push(created[0]);
        } catch (_) {}
      }
    }

    // Create basic-draft records (20 good ones)
    const draftIds = [];
    console.log('Force-inserting 20 basic-draft records (published)...');
    for (let i = 1; i <= 20; i++) {
      const data = { ...createGoodRecord('Normal data', i) };
      const ok = await forceInsert('api::basic-draft.basic-draft', {
        ...data,
        publishedAt: new Date().toISOString(),
      });
      if (ok) {
        try {
          const created = await strapi.db.query('api::basic-draft.basic-draft').findMany({
            orderBy: { id: 'desc' },
            limit: 1,
          });
          if (created && created[0]) draftIds.push(created[0]);
        } catch (_) {}
      }
    }

    // Create relations-live (20)
    console.log('Creating 20 relations-live records...');
    for (let i = 1; i <= 20; i++) {
      try {
        await strapi.entityService.create('api::relations-live.relations-live', {
          data: createRelationRecord('Relation live', i, liveIds),
        });
      } catch (e) {
        console.log(
          `Failed to create relations-live ${i} via service: ${
            e?.message || e
          } -> forcing raw insert (name only)`
        );
        await forceInsert('api::relations-live.relations-live', {
          name: `Relation live ${i}`,
        });
      }
    }

    // Create relations-draft (20)
    console.log('Creating 20 relations-draft records...');
    for (let i = 1; i <= 20; i++) {
      try {
        const entry = await strapi.entityService.create('api::relations-draft.relations-draft', {
          data: createRelationRecord('Relation draft', i, draftIds),
        });
        try {
          await strapi.entityService.update('api::relations-draft.relations-draft', entry.id, {
            data: { publishedAt: new Date() },
          });
        } catch (e) {
          console.log(`Failed to publish relations-draft ${i}: ${e?.message || e}`);
        }
      } catch (e) {
        console.log(
          `Failed to create relations-draft ${i} via service: ${
            e?.message || e
          } -> forcing raw insert (name + published)`
        );
        await forceInsert('api::relations-draft.relations-draft', {
          name: `Relation draft ${i}`,
          publishedAt: new Date().toISOString(),
        });
      }
    }

    console.log('Seeding complete!');
  } catch (error) {
    console.error('Error seeding:', error?.message || error);
  }
};
