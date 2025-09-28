import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { LanguagePack } from './schemas/language-pack.schema';
import { CreateLanguagePackDto, UpdateLanguagePackDto } from './dto/language-pack.dto';
import * as fs from 'fs';
import * as path from 'path';

@Injectable()
export class LanguagePackService {
  private readonly languagePackPath = path.join(process.cwd(), 'src', 'language-pack', 'packs');

  constructor(
    @InjectModel(LanguagePack.name)
    private readonly languagePackModel: Model<LanguagePack>,
  ) {
    this.ensureLanguagePackDirectory();
    this.loadDefaultLanguagePacks();
  }

  private ensureLanguagePackDirectory() {
    if (!fs.existsSync(this.languagePackPath)) {
      fs.mkdirSync(this.languagePackPath, { recursive: true });
    }
  }

  private async loadDefaultLanguagePacks() {
    const defaultLanguages = ['en', 'es', 'fr', 'de', 'ja', 'ko', 'zh-CN', 'zh-TW', 'id'];

    for (const languageCode of defaultLanguages) {
      const packPath = path.join(this.languagePackPath, `${languageCode}.json`);

      if (!fs.existsSync(packPath)) {
        await this.createDefaultLanguagePack(languageCode);
      }
    }

    // Ensure database has language pack records
    for (const languageCode of defaultLanguages) {
      const existingPack = await this.languagePackModel.findOne({ languageCode });

      if (!existingPack) {
        const packData = this.loadLanguagePackFromFile(languageCode);
        if (packData) {
          await this.languagePackModel.create({
            languageCode,
            name: this.getLanguageName(languageCode),
            version: '1.0.0',
            keys: packData,
            isActive: languageCode === 'en', // English as default
            lastUpdated: new Date(),
          });
        }
      }
    }
  }

  private getLanguageName(languageCode: string): string {
    const languageNames: Record<string, string> = {
      'en': 'English',
      'es': 'Español',
      'fr': 'Français',
      'de': 'Deutsch',
      'ja': '日本語',
      'ko': '한국어',
      'zh-CN': '简体中文',
      'zh-TW': '繁體中文',
      'id': 'Bahasa Indonesia',
    };

    return languageNames[languageCode] || languageCode;
  }

  private async createDefaultLanguagePack(languageCode: string) {
    const defaultKeys = {
      // Common UI elements
      'common.loading': 'Loading...',
      'common.error': 'Error',
      'common.success': 'Success',
      'common.cancel': 'Cancel',
      'common.save': 'Save',
      'common.delete': 'Delete',
      'common.edit': 'Edit',
      'common.close': 'Close',
      'common.confirm': 'Confirm',
      'common.back': 'Back',
      'common.next': 'Next',
      'common.previous': 'Previous',
      'common.search': 'Search',
      'common.filter': 'Filter',
      'common.sort': 'Sort',
      'common.refresh': 'Refresh',

      // Authentication
      'auth.login': 'Login',
      'auth.logout': 'Logout',
      'auth.register': 'Register',
      'auth.email': 'Email',
      'auth.password': 'Password',
      'auth.welcome_back': 'Welcome Back',
      'auth.sign_in_description': 'Sign in to your QuickUploader account',
      'auth.email_hint': 'Enter your email',
      'auth.password_hint': 'Enter your password',
      'auth.sign_in': 'Sign In',
      'auth.sign_up': 'Sign Up',
      'auth.no_account': 'Don\'t have an account? ',
      'auth.email_required': 'Email is required',
      'auth.email_invalid': 'Please enter a valid email',
      'auth.password_required': 'Password is required',
      'auth.password_min_length': 'Password must be at least 6 characters',
      'auth.confirmPassword': 'Confirm Password',
      'auth.forgotPassword': 'Forgot Password?',
      'auth.rememberMe': 'Remember Me',
      'auth.loginSuccess': 'Login successful',
      'auth.loginError': 'Login failed',
      'auth.logoutSuccess': 'Logged out successfully',
      'auth.registerSuccess': 'Registration successful',
      'auth.registerError': 'Registration failed',

      // File management
      'files.upload': 'Upload',
      'files.download': 'Download',
      'files.delete': 'Delete File',
      'files.rename': 'Rename',
      'files.share': 'Share',
      'files.move': 'Move',
      'files.copy': 'Copy',
      'files.size': 'Size',
      'files.dateUploaded': 'Date Uploaded',
      'files.lastModified': 'Last Modified',
      'files.type': 'Type',
      'files.name': 'Name',
      'files.noFiles': 'No files found',
      'files.uploadProgress': 'Upload Progress',
      'files.uploadComplete': 'Upload Complete',
      'files.uploadFailed': 'Upload Failed',
      'files.selectFiles': 'Select Files',
      'files.dragAndDrop': 'Drag and drop files here',
      'files.maxFileSize': 'Maximum file size exceeded',
      'files.invalidFileType': 'Invalid file type',

      // Dashboard
      'dashboard.title': 'Dashboard',
      'dashboard.myFiles': 'My Files',
      'dashboard.recentFiles': 'Recent Files',
      'dashboard.sharedFiles': 'Shared Files',
      'dashboard.favoriteFiles': 'Favorite Files',
      'dashboard.totalStorage': 'Total Storage',
      'dashboard.usedStorage': 'Used Storage',
      'dashboard.availableStorage': 'Available Storage',
      'dashboard.storageQuota': 'Storage Quota',

      // Settings
      'settings.title': 'Settings',
      'settings.profile': 'Profile',
      'settings.account': 'Account',
      'settings.security': 'Security',
      'settings.privacy': 'Privacy',
      'settings.language': 'Language',
      'settings.theme': 'Theme',
      'settings.notifications': 'Notifications',
      'settings.storage': 'Storage',

      // Errors
      'error.fileNotFound': 'File not found',
      'error.accessDenied': 'Access denied',
      'error.networkError': 'Network error',
      'error.serverError': 'Server error',
      'error.unknownError': 'Unknown error occurred',
      'error.sessionExpired': 'Session expired',
      'error.invalidCredentials': 'Invalid credentials',

      // Notifications
      'notification.fileUploaded': 'File uploaded successfully',
      'notification.fileDeleted': 'File deleted successfully',
      'notification.fileShared': 'File shared successfully',
      'notification.settingsUpdated': 'Settings updated successfully',
      'notification.profileUpdated': 'Profile updated successfully',
      'notification.passwordChanged': 'Password changed successfully',

      // Language selector
      'language.current': 'Current Language',
      'language.select': 'Select Language',
      'language.change': 'Change Language',
      'language.changed': 'Language changed successfully',
      'language.changeError': 'Failed to change language',
    };

    // Apply basic translations for supported languages
    const translatedKeys = this.translateKeys(defaultKeys, languageCode);

    const packPath = path.join(this.languagePackPath, `${languageCode}.json`);
    fs.writeFileSync(packPath, JSON.stringify(translatedKeys, null, 2), 'utf-8');
  }

  private translateKeys(keys: Record<string, string>, languageCode: string): Record<string, string> {
    // Basic translations for demonstration
    // In production, you'd integrate with a translation service
    const translations: Record<string, Record<string, string>> = {
      'es': {
        'common.loading': 'Cargando...',
        'common.error': 'Error',
        'common.success': 'Éxito',
        'common.cancel': 'Cancelar',
        'common.save': 'Guardar',
        'common.delete': 'Eliminar',
        'common.edit': 'Editar',
        'common.close': 'Cerrar',
        'auth.login': 'Iniciar Sesión',
        'auth.logout': 'Cerrar Sesión',
        'auth.register': 'Registrarse',
        'auth.email': 'Correo Electrónico',
        'auth.password': 'Contraseña',
        'auth.welcome_back': 'Bienvenido de Nuevo',
        'auth.sign_in_description': 'Inicia sesión en tu cuenta de QuickUploader',
        'auth.email_hint': 'Ingresa tu correo electrónico',
        'auth.password_hint': 'Ingresa tu contraseña',
        'auth.sign_in': 'Iniciar Sesión',
        'auth.sign_up': 'Registrarse',
        'auth.no_account': '¿No tienes una cuenta? ',
        'auth.email_required': 'El correo electrónico es obligatorio',
        'auth.email_invalid': 'Por favor ingresa un correo electrónico válido',
        'auth.password_required': 'La contraseña es obligatoria',
        'auth.password_min_length': 'La contraseña debe tener al menos 6 caracteres',
        'files.upload': 'Subir',
        'files.download': 'Descargar',
        'files.delete': 'Eliminar Archivo',
        'dashboard.title': 'Panel de Control',
        'settings.title': 'Configuración',
        'settings.language': 'Idioma',
      },
      'fr': {
        'common.loading': 'Chargement...',
        'common.error': 'Erreur',
        'common.success': 'Succès',
        'common.cancel': 'Annuler',
        'common.save': 'Sauvegarder',
        'common.delete': 'Supprimer',
        'auth.login': 'Connexion',
        'auth.logout': 'Déconnexion',
        'auth.register': "S'inscrire",
        'auth.email': 'E-mail',
        'auth.password': 'Mot de passe',
        'auth.welcome_back': 'Bon Retour',
        'auth.sign_in_description': 'Connectez-vous à votre compte QuickUploader',
        'auth.email_hint': 'Entrez votre e-mail',
        'auth.password_hint': 'Entrez votre mot de passe',
        'auth.sign_in': 'Se Connecter',
        'auth.sign_up': "S'inscrire",
        'auth.no_account': "Vous n'avez pas de compte ? ",
        'auth.email_required': "L'e-mail est obligatoire",
        'auth.email_invalid': 'Veuillez entrer un e-mail valide',
        'auth.password_required': 'Le mot de passe est obligatoire',
        'auth.password_min_length': 'Le mot de passe doit contenir au moins 6 caractères',
        'files.upload': 'Télécharger',
        'files.download': 'Télécharger',
        'dashboard.title': 'Tableau de bord',
        'settings.language': 'Langue',
      },
      'id': {
        'common.loading': 'Memuat...',
        'common.error': 'Kesalahan',
        'common.success': 'Berhasil',
        'common.cancel': 'Batal',
        'common.save': 'Simpan',
        'common.delete': 'Hapus',
        'auth.login': 'Masuk',
        'auth.logout': 'Keluar',
        'auth.register': 'Daftar',
        'auth.email': 'Email',
        'auth.password': 'Kata Sandi',
        'auth.welcome_back': 'Selamat Datang Kembali',
        'auth.sign_in_description': 'Masuk ke akun QuickUploader Anda',
        'auth.email_hint': 'Masukkan email Anda',
        'auth.password_hint': 'Masukkan kata sandi Anda',
        'auth.sign_in': 'Masuk',
        'auth.sign_up': 'Daftar',
        'auth.no_account': 'Tidak punya akun? ',
        'auth.email_required': 'Email wajib diisi',
        'auth.email_invalid': 'Harap masukkan email yang valid',
        'auth.password_required': 'Kata sandi wajib diisi',
        'auth.password_min_length': 'Kata sandi harus minimal 6 karakter',
        'files.upload': 'Unggah',
        'files.download': 'Unduh',
        'files.delete': 'Hapus File',
        'dashboard.title': 'Dasbor',
        'settings.title': 'Pengaturan',
        'settings.language': 'Bahasa',
      },
      'de': {
        'common.loading': 'Wird geladen...',
        'common.error': 'Fehler',
        'common.success': 'Erfolgreich',
        'common.cancel': 'Abbrechen',
        'common.save': 'Speichern',
        'common.delete': 'Löschen',
        'auth.login': 'Anmelden',
        'auth.logout': 'Abmelden',
        'auth.register': 'Registrieren',
        'auth.email': 'E-Mail',
        'auth.password': 'Passwort',
        'auth.welcome_back': 'Willkommen zurück',
        'auth.sign_in_description': 'Melden Sie sich bei Ihrem QuickUploader-Konto an',
        'auth.email_hint': 'Geben Sie Ihre E-Mail ein',
        'auth.password_hint': 'Geben Sie Ihr Passwort ein',
        'auth.sign_in': 'Anmelden',
        'auth.sign_up': 'Registrieren',
        'auth.no_account': 'Haben Sie kein Konto? ',
        'auth.email_required': 'E-Mail ist erforderlich',
        'auth.email_invalid': 'Bitte geben Sie eine gültige E-Mail ein',
        'auth.password_required': 'Passwort ist erforderlich',
        'auth.password_min_length': 'Das Passwort muss mindestens 6 Zeichen lang sein',
        'files.upload': 'Hochladen',
        'files.download': 'Herunterladen',
        'files.delete': 'Datei löschen',
        'dashboard.title': 'Dashboard',
        'settings.title': 'Einstellungen',
        'settings.language': 'Sprache',
      }
    };

    if (languageCode === 'en') {
      return keys;
    }

    const languageTranslations = translations[languageCode] || {};
    const result = { ...keys };

    Object.keys(languageTranslations).forEach(key => {
      if (result[key]) {
        result[key] = languageTranslations[key];
      }
    });

    return result;
  }

  async getAvailableLanguages() {
    const languages = await this.languagePackModel
      .find({ isActive: true })
      .select('languageCode name version lastUpdated')
      .sort({ name: 1 });

    return languages.map(lang => ({
      code: lang.languageCode,
      name: lang.name,
      version: lang.version,
      lastUpdated: lang.lastUpdated,
    }));
  }

  async getLanguagePack(languageCode: string) {
    const languagePack = await this.languagePackModel.findOne({
      languageCode,
      isActive: true,
    });

    if (!languagePack) {
      return null;
    }

    return {
      code: languagePack.languageCode,
      name: languagePack.name,
      version: languagePack.version,
      keys: languagePack.keys,
      lastUpdated: languagePack.lastUpdated,
    };
  }

  async getLanguagePackVersion(languageCode: string): Promise<string> {
    const languagePack = await this.languagePackModel.findOne({
      languageCode,
      isActive: true,
    });

    return languagePack?.version || '1.0.0';
  }

  async getLanguagePackKeys(languageCode: string, namespace?: string) {
    const languagePack = await this.languagePackModel.findOne({
      languageCode,
      isActive: true,
    });

    if (!languagePack) {
      throw new HttpException(
        `Language pack for '${languageCode}' not found`,
        HttpStatus.NOT_FOUND,
      );
    }

    let keys = languagePack.keys;

    if (namespace) {
      const filteredKeys: Record<string, string> = {};
      Object.keys(keys).forEach(key => {
        if (key.startsWith(`${namespace}.`)) {
          filteredKeys[key] = keys[key];
        }
      });
      keys = filteredKeys;
    }

    return keys;
  }

  async getLanguagePackWithFallback(primaryLanguage: string, fallbackLanguage: string) {
    const primaryPack = await this.getLanguagePack(primaryLanguage);
    const fallbackPack = await this.getLanguagePack(fallbackLanguage);

    if (!fallbackPack) {
      throw new HttpException(
        `Fallback language pack for '${fallbackLanguage}' not found`,
        HttpStatus.NOT_FOUND,
      );
    }

    const mergedKeys = { ...fallbackPack.keys };

    if (primaryPack) {
      Object.assign(mergedKeys, primaryPack.keys);
    }

    return {
      code: primaryLanguage,
      name: primaryPack?.name || primaryLanguage,
      version: primaryPack?.version || '1.0.0',
      keys: mergedKeys,
      fallback: fallbackLanguage,
      lastUpdated: primaryPack?.lastUpdated || fallbackPack.lastUpdated,
    };
  }

  private loadLanguagePackFromFile(languageCode: string): Record<string, string> | null {
    try {
      const packPath = path.join(this.languagePackPath, `${languageCode}.json`);
      if (fs.existsSync(packPath)) {
        const content = fs.readFileSync(packPath, 'utf-8');
        return JSON.parse(content);
      }
      return null;
    } catch (error) {
      console.error(`Error loading language pack for ${languageCode}:`, error);
      return null;
    }
  }

  async createLanguagePack(createLanguagePackDto: CreateLanguagePackDto) {
    const existingPack = await this.languagePackModel.findOne({
      languageCode: createLanguagePackDto.languageCode,
    });

    if (existingPack) {
      throw new HttpException(
        `Language pack for '${createLanguagePackDto.languageCode}' already exists`,
        HttpStatus.BAD_REQUEST,
      );
    }

    const languagePack = new this.languagePackModel({
      ...createLanguagePackDto,
      lastUpdated: new Date(),
    });

    const savedPack = await languagePack.save();

    // Save to file system as well
    const packPath = path.join(this.languagePackPath, `${createLanguagePackDto.languageCode}.json`);
    fs.writeFileSync(packPath, JSON.stringify(createLanguagePackDto.keys, null, 2), 'utf-8');

    return savedPack;
  }

  async updateLanguagePack(languageCode: string, updateLanguagePackDto: UpdateLanguagePackDto) {
    const languagePack = await this.languagePackModel.findOneAndUpdate(
      { languageCode },
      {
        ...updateLanguagePackDto,
        lastUpdated: new Date(),
      },
      { new: true },
    );

    if (!languagePack) {
      throw new HttpException(
        `Language pack for '${languageCode}' not found`,
        HttpStatus.NOT_FOUND,
      );
    }

    // Update file system
    if (updateLanguagePackDto.keys) {
      const packPath = path.join(this.languagePackPath, `${languageCode}.json`);
      fs.writeFileSync(packPath, JSON.stringify(updateLanguagePackDto.keys, null, 2), 'utf-8');
    }

    return languagePack;
  }

  async deleteLanguagePack(languageCode: string) {
    const result = await this.languagePackModel.deleteOne({ languageCode });

    if (result.deletedCount === 0) {
      throw new HttpException(
        `Language pack for '${languageCode}' not found`,
        HttpStatus.NOT_FOUND,
      );
    }

    // Remove from file system
    const packPath = path.join(this.languagePackPath, `${languageCode}.json`);
    if (fs.existsSync(packPath)) {
      fs.unlinkSync(packPath);
    }

    return result;
  }
}