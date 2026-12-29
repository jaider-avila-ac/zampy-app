// Equivalente a src/services/api.js en React

/// Para probar contra un servidor local: --dart-define=API_BASE=http://localhost:8083 --dart-define=WS_BASE=ws://localhost:8083
const kApiBase = String.fromEnvironment('API_BASE', defaultValue: 'https://manzana.zammpy.com');
const kWsBase = String.fromEnvironment('WS_BASE', defaultValue: 'wss://manzana.zammpy.com');
const kGoogleAuthUrl = '$kApiBase/oauth2/authorization/google';
