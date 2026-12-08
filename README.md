# VoiceChangerDialer (iOS + Twilio VoIP)

Aplicación marcadora VoIP para iOS (SwiftUI) con selector en vivo de **3 voces** (**Mujer**, **Hombre Ranchero**, **Privacidad Sutil**) y modo **Natural**, además de transición automática opcional al iniciar la llamada (primer instante normal y luego voz alterada durante el resto de la conversación).

## Requisitos previos
1. **macOS con Xcode 15+** y cuenta de Apple Developer (para probar en iPhone físico con micrófono real).
2. **Cuenta de Twilio** con un número virtual comprado (`TWILIO_CALLER_ID`), `TWILIO_ACCOUNT_SID`, `TWILIO_API_KEY`, `TWILIO_API_SECRET` y un `TwiML App SID`.
3. **Node.js 18+** para el servidor de tokens y webhooks TwiML.

## 1. Subir al repositorio de Victor Hugo Ramirez Salgado
```bash
git init
git add .
git commit -m "feat: app iOS VoiceChangerDialer con Mujer, Hombre Ranchero, Privacidad Sutil y transición automática"
git remote add origin <URL_DEL_REPO_DE_VICTOR_HUGO_RAMIREZ_SALGADO>
git branch -M main
git push -u origin main
```

## 2. Levantar el backend (Twilio)
```bash
cd backend
cp .env.example .env
# Completa .env con tus credenciales de Twilio
npm install
npm start
```
Expón el puerto `3000` con `ngrok http 3000` y configura la URL `https://<tu-ngrok>/voice` como Voice Request URL en tu TwiML App de Twilio.

## 3. Ejecutar en iOS (Xcode)
1. Crea un nuevo proyecto **iOS App** en Xcode (SwiftUI) llamado `VoiceChangerDialer` o importa los archivos de `ios-app/Sources/`.
2. Agrega el paquete Swift Package Manager oficial de Twilio Voice:
   `https://github.com/twilio/twilio-voice-ios`
3. En **Signing & Capabilities**, activa **Background Modes** (`Audio, AirPlay, and Picture in Picture` y `Voice over IP`) y **Push Notifications**.
4. En `Info.plist`, agrega `NSMicrophoneUsageDescription`.
5. Actualiza `backendBaseURL` en `CallManager.swift` con tu URL de `ngrok` o servidor.
6. Compila y ejecuta en tu iPhone (`Cmd + R`).
