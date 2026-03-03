#!/usr/bin/env node

/**
 * Script de diagnostic Prisma - Vérification de la configuration
 * Utilisation: node diagnose-prisma.js
 */

const fs = require('fs');
const path = require('path');

const colors = {
  reset: '\x1b[0m',
  bright: '\x1b[1m',
  green: '\x1b[32m',
  red: '\x1b[31m',
  yellow: '\x1b[33m',
  cyan: '\x1b[36m',
  gray: '\x1b[90m',
};

function log(message, color = 'reset') {
  console.log(`${colors[color]}${message}${colors.reset}`);
}

function check(condition, successMsg, errorMsg) {
  if (condition) {
    log(`✓ ${successMsg}`, 'green');
    return true;
  } else {
    log(`✗ ${errorMsg}`, 'red');
    return false;
  }
}

log('\n=====================================', 'cyan');
log('   DIAGNOSTIC CONFIGURATION PRISMA', 'cyan');
log('=====================================\n', 'cyan');

let allGood = true;

// 1. Vérifier les fichiers
log('[1/4] Vérification des fichiers...', 'bright');

const files = {
  '.env': path.join(__dirname, '.env'),
  'prisma/schema.prisma': path.join(__dirname, 'prisma', 'schema.prisma'),
  'src/prisma/prisma.service.ts': path.join(__dirname, 'src', 'prisma', 'prisma.service.ts'),
  'package.json': path.join(__dirname, 'package.json'),
};

for (const [name, filePath] of Object.entries(files)) {
  const exists = fs.existsSync(filePath);
  allGood = check(exists, `${name} trouvé`, `${name} manquant`) && allGood;
}

// 2. Vérifier le contenu de .env
log('\n[2/4] Vérification de .env...', 'bright');

try {
  const envContent = fs.readFileSync('.env', 'utf-8');
  const hasDbUrl = envContent.includes('DATABASE_URL');
  const hasJwtSecret = envContent.includes('JWT_SECRET');
  const dbUrlMatch = envContent.match(/DATABASE_URL="([^"]+)"/);
  
  allGood = check(hasDbUrl, '.env contient DATABASE_URL', '.env manque DATABASE_URL') && allGood;
  allGood = check(hasJwtSecret, '.env contient JWT_SECRET', '.env manque JWT_SECRET') && allGood;
  
  if (dbUrlMatch) {
    const dbUrl = dbUrlMatch[1];
    log(`  📍 DATABASE_URL: ${dbUrl}`, 'gray');
    
    // Vérifier le format
    const isCorrectFormat = dbUrl.match(/^mysql:\/\/root:@localhost:3306\//);
    allGood = check(
      isCorrectFormat,
      'DATABASE_URL au format correct (XAMPP)',
      'DATABASE_URL format incorrect'
    ) && allGood;
  }
} catch (error) {
  log(`  ✗ Erreur lecture .env: ${error.message}`, 'red');
  allGood = false;
}

// 3. Vérifier schema.prisma
log('\n[3/4] Vérification de schema.prisma...', 'bright');

try {
  const schemaContent = fs.readFileSync('prisma/schema.prisma', 'utf-8');
  
  const hasMysql = schemaContent.includes('provider = "mysql"');
  const hasEnvUrl = schemaContent.includes('env("DATABASE_URL")');
  const hasClient = schemaContent.includes('provider = "prisma-client-js"');
  
  allGood = check(hasMysql, 'Provider MySQL configuré', 'Provider MySQL manquant') && allGood;
  allGood = check(hasEnvUrl, 'Utilise env("DATABASE_URL")', 'Ne lit pas .env') && allGood;
  allGood = check(hasClient, 'Prisma Client configuré', 'Prisma Client manquant') && allGood;
  
  // Compter les modèles
  const models = (schemaContent.match(/^model \w+/gm) || []).length;
  log(`  📊 Modèles Prisma trouvés: ${models}`, 'gray');
  allGood = check(models >= 15, 'Minimum 15 modèles présents', `Seulement ${models} modèles`) && allGood;
  
} catch (error) {
  log(`  ✗ Erreur lecture schema: ${error.message}`, 'red');
  allGood = false;
}

// 4. Vérifier package.json
log('\n[4/4] Vérification de package.json...', 'bright');

try {
  const packageJson = JSON.parse(fs.readFileSync('package.json', 'utf-8'));
  
  const hasNestCommon = !!packageJson.dependencies['@nestjs/common'];
  const hasPrisma = !!packageJson.dependencies['@prisma/client'];
  const hasJwt = !!packageJson.dependencies['@nestjs/jwt'];
  
  allGood = check(hasNestCommon, '@nestjs/common installé', '@nestjs/common manquant') && allGood;
  allGood = check(hasPrisma, '@prisma/client installé', '@prisma/client manquant') && allGood;
  allGood = check(hasJwt, '@nestjs/jwt installé', '@nestjs/jwt manquant') && allGood;
  
  log(`  📦 Version Node: ${packageJson.engines?.node || 'non spécifiée'}`, 'gray');
  
} catch (error) {
  log(`  ✗ Erreur lecture package.json: ${error.message}`, 'red');
  allGood = false;
}

// 5. Résumé
log('\n=====================================', 'cyan');

if (allGood) {
  log('   ✓ CONFIGURATION VALIDE', 'green');
  log('   Vous pouvez lancer le setup!', 'green');
  log('', 'cyan');
  log('Procédure:', 'bright');
  log('1. Démarrer XAMPP MySQL', 'cyan');
  log('2. Exécuter: npx prisma migrate dev --name init', 'cyan');
  log('3. Lancer: npm run start:dev', 'cyan');
  log('', 'gray');
} else {
  log('   ✗ PROBLÈMES DÉTECTÉS', 'red');
  log('   Veuillez corriger les erreurs ci-dessus', 'red');
  log('', 'gray');
  log('Aide:', 'bright');
  log('• Copier .env.example vers .env', 'yellow');
  log('• Vérifier la DATABASE_URL', 'yellow');
  log('• S\'assurer que XAMPP est bien configuré', 'yellow');
  process.exit(1);
}

log('=====================================\n', 'cyan');
