const mysql = require('mysql2');
const dotenv = require('dotenv');

// Load env vars from backend/.env (existing in your project)
dotenv.config({ path: __dirname + '/../.env' });

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

console.log('✓ Using Real MySQL Database (XAMPP)');

const db = {
  getConnection: async () => {
    const connection = await pool.promise();

    return {
      execute: async (query, params = []) => {
        const [rows] = await connection.query(query, params);
        return [rows];
      },
      release: () => {}
    };
  }
};

module.exports = db;

