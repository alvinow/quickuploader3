const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const readline = require('readline');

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

// Create readline interface
const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout
});

function askQuestion(question) {
  return new Promise((resolve) => {
    rl.question(question, (answer) => {
      resolve(answer);
    });
  });
}

function askPassword(question) {
  return new Promise((resolve) => {
    process.stdout.write(question);
    process.stdin.setRawMode(true);
    let password = '';

    process.stdin.on('data', function(char) {
      char = char.toString();

      switch(char) {
        case '\n':
        case '\r':
        case '\u0004':
          process.stdin.setRawMode(false);
          process.stdout.write('\n');
          resolve(password);
          break;
        case '\u0003':
          process.exit();
          break;
        case '\u007f': // backspace
          if (password.length > 0) {
            password = password.substring(0, password.length - 1);
            process.stdout.write('\b \b');
          }
          break;
        default:
          password += char;
          process.stdout.write('*');
          break;
      }
    });
  });
}

async function createAdminUserInteractive() {
  try {
    console.log('🚀 QuickUploader Admin User Creator');
    console.log('=====================================\n');

    // Get database connection string
    const dbUrl = process.env.MONGODB_URI || 'mongodb://localhost:27017/quickuploader';
    console.log(`📊 Connecting to: ${dbUrl.replace(/\/\/.*@/, '//***:***@')}`);

    // Connect to MongoDB
    await mongoose.connect(dbUrl);
    console.log('✅ Connected to MongoDB\n');

    // Get admin details interactively
    const email = await askQuestion('📧 Admin Email: ');

    if (!email || !email.includes('@')) {
      console.log('❌ Please provide a valid email address');
      process.exit(1);
    }

    // Check if admin user already exists
    const existingAdmin = await User.findOne({ email });
    if (existingAdmin) {
      console.log(`❌ User already exists with email: ${email}`);
      const overwrite = await askQuestion('⚠️  Do you want to update this user to admin? (y/N): ');

      if (overwrite.toLowerCase() !== 'y' && overwrite.toLowerCase() !== 'yes') {
        console.log('Operation cancelled.');
        process.exit(0);
      }

      // Update existing user to admin
      existingAdmin.role = 'admin';
      existingAdmin.status = 'active';
      await existingAdmin.save();

      console.log('✅ User updated to admin successfully!');
      console.log('📧 Email:', email);
      process.exit(0);
    }

    const password = await askPassword('🔑 Admin Password: ');

    if (!password || password.length < 6) {
      console.log('\n❌ Password must be at least 6 characters long');
      process.exit(1);
    }

    const confirmPassword = await askPassword('🔑 Confirm Password: ');

    if (password !== confirmPassword) {
      console.log('\n❌ Passwords do not match');
      process.exit(1);
    }

    const firstName = await askQuestion('\n👤 First Name (optional): ') || 'System';
    const lastName = await askQuestion('👤 Last Name (optional): ') || 'Administrator';

    // Hash the password
    const saltRounds = 12;
    const hashedPassword = await bcrypt.hash(password, saltRounds);

    // Create admin user
    const adminUser = new User({
      email,
      password: hashedPassword,
      role: 'admin',
      status: 'active',
      firstName,
      lastName,
      storageLimit: 53687091200, // 50GB for admin
    });

    await adminUser.save();

    console.log('\n✅ Admin user created successfully!');
    console.log('📧 Email:', email);
    console.log('👤 Name:', `${firstName} ${lastName}`);
    console.log('🔐 Role: Administrator');
    console.log('💾 Storage Limit: 50GB');
    console.log('\n⚠️  Please keep your credentials secure!');

  } catch (error) {
    console.error('\n❌ Error creating admin user:', error.message);

    if (error.code === 11000) {
      console.error('User with this email already exists!');
    }
  } finally {
    rl.close();
    await mongoose.disconnect();
    console.log('🔌 Disconnected from MongoDB');
  }
}

// Run the script
createAdminUserInteractive();