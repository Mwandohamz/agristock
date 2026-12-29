# AgriStock

A small distribution/inventory demo built with the same stack as Goldenlay Agri Ltd's Full Stack Developer posting: ASP.NET Core, Angular + NgRX, Flutter + Bloc, Swagger, Azure-ready, deployed free on Render/Netlify.

**See [ARCHITECTURE.md](./ARCHITECTURE.md) for a full plain-language walkthrough of how everything works, every endpoint, and how the pieces talk to each other.**

## Live links

- Web admin: _TBD — deploying_
- API + Swagger docs: _TBD — deploying_
- Mobile APK: _TBD — first GitHub Actions build pending a push_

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
