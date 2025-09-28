const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
require('dotenv').config();

// User schema (matching the existing schema)
const userSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  firstName: String,
  lastName: String,
  role: {
    type: String,
    enum: ['user', 'admin'],
    default: 'user'
  },
  status: {
    type: String,
    enum: ['active', 'disabled'],
    default: 'active'
  },
  storageUsed: { type: Number, default: 0 },
  storageLimit: { type: Number, default: 10737418240 }, // 10GB default
}, {
  timestamps: true
});

const User = mongoose.model('User', userSchema);

async function createTestUsers() {
  try {
    // Connect to MongoDB
    const mongoUri = process.env.MONGODB_URI || 'mongodb://localhost:27017/quickuploader';
    await mongoose.connect(mongoUri);
    console.log('Connected to MongoDB');

    // Generate 100 test users
    const users = [];
    const hashedPassword = await bcrypt.hash('testpass123', 12);

    for (let i = 1; i <= 100; i++) {
      const paddedNumber = i.toString().padStart(3, '0');
      const user = {
        email: `testuser${paddedNumber}@example.com`,
        password: hashedPassword,
        firstName: `Test`,
        lastName: `User${paddedNumber}`,
        role: 'user',
        status: Math.random() > 0.8 ? 'disabled' : 'active', // 20% disabled, 80% active
        storageUsed: Math.floor(Math.random() * 5000000000), // Random storage used up to 5GB
        storageLimit: [1073741824, 5368709120, 10737418240][Math.floor(Math.random() * 3)], // 1GB, 5GB, or 10GB
      };
      users.push(user);
    }

    // Insert users in batches to avoid memory issues
    const batchSize = 20;
    let created = 0;

    for (let i = 0; i < users.length; i += batchSize) {
      const batch = users.slice(i, i + batchSize);
      try {
        await User.insertMany(batch, { ordered: false });
        created += batch.length;
        console.log(`Created batch ${Math.ceil((i + 1) / batchSize)}: ${created}/${users.length} users`);
      } catch (error) {
        // Handle duplicate key errors gracefully
        if (error.code === 11000) {
          console.log(`Skipped some duplicate users in batch ${Math.ceil((i + 1) / batchSize)}`);
          // Count successful insertions
          const batchEmails = batch.map(u => u.email);
          const existingUsers = await User.find({ email: { $in: batchEmails } });
          const newUsers = batch.length - existingUsers.length;
          created += newUsers;
        } else {
          throw error;
        }
      }
    }

    console.log(`\n✅ Successfully created ${created} test users`);

    // Display summary
    const totalUsers = await User.countDocuments();
    const activeUsers = await User.countDocuments({ status: 'active' });
    const adminUsers = await User.countDocuments({ role: 'admin' });

    console.log('\n📊 Database Summary:');
    console.log(`Total users: ${totalUsers}`);
    console.log(`Active users: ${activeUsers}`);
    console.log(`Admin users: ${adminUsers}`);
    console.log(`Regular users: ${totalUsers - adminUsers}`);

  } catch (error) {
    console.error('❌ Error creating test users:', error);
  } finally {
    await mongoose.disconnect();
    console.log('\n🔌 Disconnected from MongoDB');
  }
}

// Run the script
createTestUsers();