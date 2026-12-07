
import db from './config/database.js';

async function main() {
  try {
    await db.execute(`
      ALTER TABLE users
      ADD COLUMN profile_image LONGTEXT NULL
    `);

    console.log('Profile image column added successfully.');
  } catch (error) {
    console.error('Database update failed:', error);
  } finally {
    await db.end();
  }
}

main();
