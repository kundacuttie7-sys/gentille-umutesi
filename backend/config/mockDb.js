// Mock In-Memory Database for Testing
// Stores users data in memory without requiring MySQL

let users = [];
let userIdCounter = 1;

const mockDb = {
  // Mock connection object
  getConnection: async () => ({
    execute: async (query, params = []) => {
      console.log(`[Mock DB Query]: ${query}`);
      console.log(`[Mock DB Params]:`, params);

      // SELECT queries
      if (query.includes('SELECT') && query.includes('FROM users WHERE email')) {
        const email = params[0];
        const found = users.filter(u => u.email === email);
        return [found];
      }

      if (query.includes('SELECT') && query.includes('FROM users WHERE id')) {
        const id = params[0];
        const found = users.filter(u => u.id === parseInt(id));
        return [found];
      }

      if (query.includes('SELECT') && query.includes('FROM users') && !query.includes('WHERE')) {
        return [users];
      }

      // INSERT query
      if (query.includes('INSERT INTO users')) {
        const [username, email, password, role] = params;
        const newUser = {
          id: userIdCounter++,
          username,
          email,
          password,
          role,
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        };
        users.push(newUser);
        return [{ insertId: newUser.id }];
      }

      // UPDATE query
      if (query.includes('UPDATE users SET')) {
        const id = params[params.length - 1];
        const user = users.find(u => u.id === parseInt(id));
        if (user) {
          // Parse what fields to update based on the query
          let updateIndex = 0;
          if (query.includes('username = ?')) {
            user.username = params[updateIndex++];
          }
          if (query.includes('email = ?')) {
            user.email = params[updateIndex++];
          }
          if (query.includes('role = ?')) {
            user.role = params[updateIndex++];
          }
          user.updated_at = new Date().toISOString();
        }
        return [{ affectedRows: user ? 1 : 0 }];
      }

      // DELETE query
      if (query.includes('DELETE FROM users')) {
        const id = params[0];
        const initialLength = users.length;
        users = users.filter(u => u.id !== parseInt(id));
        return [{ affectedRows: initialLength - users.length }];
      }

      return [[]];
    },
    release: () => {} // Mock release
  })
};

// Helper function to reset mock database
mockDb.reset = () => {
  users = [];
  userIdCounter = 1;
};

// Helper to get all users (for debugging)
mockDb.getAllUsers = () => users;

module.exports = mockDb;
