const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

// User schema definition (simplified for this script)
const userSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  role: { type: String, enum: ['user', 'admin'], default: 'user' },
  status: { type: String, enum: ['active', 'disabled'], default: 'active' },
  firstName: String,
  lastName: String,
  storageUsed: { type: Number, default: 0 },
  storageLimit: { type: Number, default: 10737418240 }, // 10GB in bytes
  createdAt: { type: Date, default: Date.now },
  updatedAt: { type: Date, default: Date.now }
}, { timestamps: true });

const User = mongoose.model('User', userSchema);

async function createAdminUser() {
  try {
    // Connect to MongoDB
    await mongoose.connect('mongodb://localhost:27017/quickuploader');

    console.log('Connected to MongoDB');

    // Admin user details
    const adminEmail = 'admin@quickuploader.com';
    const adminPassword = 'admin123'; // Change this to a secure password
    const adminFirstName = 'System';
    const adminLastName = 'Administrator';

    // Check if admin user already exists
    const existingAdmin = await User.findOne({ email: adminEmail });
    if (existingAdmin) {
      console.log('Admin user already exists with email:', adminEmail);
      process.exit(0);
    }

    // Hash the password
    const saltRounds = 12;
    const hashedPassword = await bcrypt.hash(adminPassword, saltRounds);

    // Create admin user
    const adminUser = new User({
      email: adminEmail,
      password: hashedPassword,
      role: 'admin',
      status: 'active',
      firstName: adminFirstName,
      lastName: adminLastName,
      storageLimit: 53687091200, // 50GB for admin
    });

    await adminUser.save();

    console.log('✅ Admin user created successfully!');
    console.log('📧 Email:', adminEmail);
    console.log('🔑 Password:', adminPassword);
    console.log('⚠️  Please change the password after first login!');

  } catch (error) {
    console.error('❌ Error creating admin user:', error.message);

    if (error.code === 11000) {
      console.error('Admin user with this email already exists!');
    }
  } finally {
    await mongoose.disconnect();
    console.log('Disconnected from MongoDB');
  }
}

// Run the script
createAdminUser();