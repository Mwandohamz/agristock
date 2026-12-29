# AgriStock

A small distribution/inventory demo built with the same stack as Goldenlay Agri Ltd's Full Stack Developer posting: ASP.NET Core, Angular + NgRX, Flutter + Bloc, Swagger, Azure-ready, deployed free on Render/Netlify.

**See [ARCHITECTURE.md](./ARCHITECTURE.md) for a full plain-language walkthrough of how everything works, every endpoint, and how the pieces talk to each other.**

## Live links

- Web admin: https://goldenlay.netlify.app/
- API + Swagger docs: https://agristock-6h7e.onrender.com/
- Mobile APK: https://github.com/Mwandohamz/agristock/releases/latest/download/agristock-mobile.apk

## Run it locally

**API**
```
cd AgriStock.Api
dotnet run
```
Swagger UI opens at the printed `http://localhost:PORT/`.

**Web admin**
```
cd agristock-admin
npm install
npm start
```

**Mobile**
```
cd agristock_mobile
flutter pub get
flutter run
```
