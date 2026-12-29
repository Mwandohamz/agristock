# AgriStock — How It All Works

A practice project built to mirror Goldenlay's actual job posting stack: ASP.NET Core, Angular (NgRX, NX pattern), Flutter (Bloc), Azure-ready, Swagger-documented, deployed for free. This file explains every moving part in plain language — what it is, what it talks to, and why it exists.

## 1. The big picture

There are **three separate codebases** in this one repository, each one independently deployable:

```
agristock/
├── AgriStock.Api/        <- the backend (.NET Core). The ONE source of truth for data.
├── agristock-admin/      <- the web admin app (Angular). For internal staff.
├── agristock_mobile/     <- the mobile app (Flutter). For retailers/customers.
└── .github/workflows/    <- automation that builds the mobile app's APK
```

Neither the web app nor the mobile app talk to each other directly, and neither stores its own data. They are both just "views" onto the same backend:

```
 Angular admin (staff) ─┐
                        ├──►  HTTP/JSON requests  ──►  ASP.NET Core API  ──►  SQLite database
 Flutter app (retailer)─┘
```

This is the same shape Goldenlay's posting described: *"internal software and the external Boma application"* both sitting on top of one backend.

## 2. The backend — `AgriStock.Api` (ASP.NET Core)

**What it does:** owns all the data (products, customers, orders) and exposes it over HTTP as JSON. Nothing is allowed to touch the database except through this API.

**Folder layout:**
- `Models/` — the shape of each thing in the system (`Product`, `Customer`, `Order`, `OrderItem`), plus `Dtos.cs` which defines the shapes used specifically in API requests/responses (kept separate from the database models on purpose — so the API's "public face" can stay stable even if the database tables change later).
- `Data/AgriStockDbContext.cs` — the Entity Framework Core "database context". This is the only class that knows how to turn C# objects into SQL and back. It also seeds three demo products and two demo customers on first run.
- `Controllers/` — one file per resource, each one a set of HTTP endpoints.
- `Program.cs` — the startup file: wires up the database, Swagger, CORS, and runs any pending database migrations automatically when the app boots.

**The endpoints (the actual API "contract"):**

| Method | URL | What it does | Who calls it |
|---|---|---|---|
| GET | `/api/products` | List every product and its current stock | Angular admin + Flutter app |
| GET | `/api/products/{id}` | One product's detail | both |
| POST | `/api/products` | Add a new product to the catalogue | Angular admin |
| PUT | `/api/products/{id}` | Edit a product (price, stock, etc.) | Angular admin |
| DELETE | `/api/products/{id}` | Remove a product | Angular admin |
| GET | `/api/customers` | List registered retailers | Angular admin |
| POST | `/api/customers` | Register a new retailer | Angular admin / Flutter |
| GET | `/api/orders` | List every order (newest first) | Angular admin |
| GET | `/api/orders/{id}` | One order's detail | both |
| **POST** | **`/api/orders`** | **Place a new order — the core transaction** | **Flutter app** |
| PUT | `/api/orders/{id}/status` | Move an order along (Pending → Confirmed → Delivered) | Angular admin |
| GET | `/health` | "Is the API alive?" check, used by the hosting platform | Render |

**The one endpoint worth understanding in detail — `POST /api/orders`:**

Request body (what the Flutter app sends):
```json
{ "customerId": 1, "items": [ { "productId": 1, "quantity": 5 } ] }
```

What the API does with it, step by step:
1. Checks the customer exists.
2. Opens a **database transaction** (so if anything fails partway, nothing is saved — you never end up with "half an order").
3. For each item: checks there's enough stock, subtracts the quantity from `StockQuantity`, and records the price *at this exact moment* (`UnitPriceAtOrderTime`) — so if the price changes next week, old orders still show what the customer actually paid.
4. Adds up the total, saves everything, commits the transaction.

Response (what comes back):
```json
{
  "id": 1, "customerId": 1, "customerName": "Kafubu Retailers Ltd",
  "orderDate": "2026-12-29T06:57:23Z", "status": "Pending", "totalAmount": 225.0,
  "items": [ { "productId": 1, "productName": "Large Eggs - Tray of 30", "quantity": 5, "unitPriceAtOrderTime": 45.0, "lineTotal": 225.0 } ]
}
```

This single endpoint is the thing worth walking an interviewer through — it's the only place with real business logic (stock-checking, price-snapshotting, all-or-nothing saving).

**Swagger:** every one of these endpoints is auto-documented and testable at the API's root URL (`/`) — `Swashbuckle.AspNetCore` reads the controllers and generates a live page where you can click "Try it out" and fire a real request without writing any code. That's literally free documentation, and it's what the Angular/Flutter developers would read to know what's available.

**Database:** SQLite (a single file, `agristock.db`) for this demo — zero setup, and EF Core's migrations (`dotnet ef migrations add ...`) describe every table change as code, so swapping to a bigger database (Postgres, Azure SQL) later is a one-line config change, not a rewrite.

## 3. The web admin — `agristock-admin` (Angular)

**What it's for:** the internal staff dashboard — viewing stock, watching orders come in.

**How a screen actually works, end to end** (using the Inventory screen as the example):

1. `ProductsListComponent` loads and dispatches an action: `store.dispatch(ProductsActions.loadProducts())`. The component itself does nothing else — it doesn't know or care where the data comes from.
2. **NgRX** is the state-management library handling what happens next. Three pieces work together:
   - `products.actions.ts` — defines the *vocabulary* of things that can happen (`loadProducts`, `loadProductsSuccess`, `loadProductsFailure`).
   - `products.effects.ts` — listens for `loadProducts`, calls `ProductService.getAll()` (an actual HTTP GET to `/api/products`), and dispatches either `loadProductsSuccess` (with the data) or `loadProductsFailure` (with the error). This is the only place that talks to the API.
   - `products.reducer.ts` — listens for those actions and updates the central store accordingly (sets `loading: true`, then fills in `items` once the data arrives).
3. The component reads the result back out via a **selector** (`selectAllProducts`) — it doesn't know *how* the data got there, just that the store now has it. When the store updates, the component re-renders automatically.

Why bother with this instead of just calling the API straight from the component? Because once five different screens all need "the current product list", you want one shared, consistent copy of that data — not five separate copies that can drift out of sync. That's exactly the problem NgRX solves, and it's why enterprise Angular apps use this pattern.

To keep things honest about time spent: **Orders** is deliberately built the simpler way (a plain service + Angular signal, no NgRX) to show both approaches side by side. Products is the "reference implementation" of the full pattern; Orders (and any future screen) would follow the same Products pattern once the app has more than one or two features reading the same data from multiple places.

**NX** — a monorepo tool for organizing multiple related Angular projects/libraries under one roof with shared tooling. This project is small enough that it doesn't need a literal NX workspace yet, but the `core/` vs `features/` vs `store/` folder split mirrors exactly how an NX library boundary would be drawn later (`core` = shared services/models, `features` = screens, `store` = state) — so adopting NX later is a restructuring, not a rewrite.

**HTML/SASS** — each component has its own scoped `.scss` file (e.g. `app.scss`) so styles never leak between components.

## 4. The mobile app — `agristock_mobile` (Flutter)

**What it's for:** the retailer-facing app — browse stock, place an order (the "Boma" equivalent).

**Same pattern as Angular, different vocabulary — Bloc instead of NgRX:**

1. `ProductsScreen` is "dumb" — it just renders whatever state the Bloc gives it (`ProductsLoading`, `ProductsLoaded`, or `ProductsError`), and sends events into the Bloc (`LoadProducts`, `PlaceOrder`) in response to taps.
2. `products_bloc.dart` is where the logic lives — on `LoadProducts`, it calls `ApiService.getProducts()` and emits `ProductsLoaded`. On `PlaceOrder`, it calls `ApiService.placeOrder(...)` (a POST to `/api/orders` — the exact same endpoint the business logic above describes), then **reloads the product list**, so the stock count the retailer sees updates immediately after their own order reduces it.
3. `ApiService` is the Dart equivalent of Angular's `ProductService`/`OrderService` — the only class that knows the API's URL and JSON shapes.

**Why Bloc specifically:** it forces a strict one-way flow (event in → state out) so the UI can never get into an inconsistent state by accident — the same core idea as NgRX, just Flutter's idiomatic version of it.

**Firebase:** not wired into this demo build (kept out to protect the build timeline) — in a production version, this is where retailer login/auth and "your order shipped" push notifications would plug in, without changing anything else in the app.

## 5. Tying it together — how a request actually travels

Example: a retailer orders 5 trays of eggs from their phone.

```
1. Retailer taps "Confirm order" in the Flutter app
2. Flutter:  ProductsScreen -> adds PlaceOrder event -> ProductsBloc
3. Bloc:     calls ApiService.placeOrder() -> HTTP POST /api/orders (JSON body)
4. Network:  request travels to the API's URL (Render, once deployed)
5. API:      OrdersController.Create() -> checks stock -> deducts stock ->
             saves to SQLite via AgriStockDbContext -> returns the saved order as JSON
6. Flutter:  Bloc receives the response -> emits ProductsLoaded with a confirmation message
7. Flutter:  UI shows a snackbar: "Order #1 placed — total ZMW 225.00"

Separately, any time later:
8. Staff member opens the Angular admin's Orders screen
9. Angular:  OrdersListComponent -> OrderService.getAll() -> HTTP GET /api/orders
10. API:     returns the same order, now visible to staff, status "Pending"
11. Staff:   updates its status to "Confirmed" -> PUT /api/orders/1/status
```

Nothing in steps 8–11 needed to know anything about how the order was placed in steps 1–7 — that's the entire point of having one backend both clients share.

## 6. Tooling and deployment — what runs where

| Tool | Role |
|---|---|
| **Git / GitHub** | version control; every change is a commit; this repo is the single shared history for all three codebases |
| **GitHub Actions** (`.github/workflows/build-mobile-apk.yml`) | automatically installs Flutter, builds the release APK, and publishes it as a downloadable GitHub Release — this exists because Flutter isn't installed wherever this was written, so CI is what actually compiles and proves the mobile app builds |
| **Docker** (`AgriStock.Api/Dockerfile`) | packages the .NET API (and everything it needs to run) into one portable image, so the hosting platform doesn't need .NET installed either — it just runs the container |
| **Render** | hosts the live API, building it straight from the Dockerfile on every push |
| **Netlify** | hosts the live Angular admin build (a static site — `netlify.toml` tells it how to build and serve it) |
| **Swagger / Swashbuckle** | auto-generated, interactive API documentation, served at the API's own root URL |
| **NuGet / NPM / pub.dev** | the three languages' package registries — where `EntityFrameworkCore`, `@ngrx/store`, and `flutter_bloc` actually get downloaded from |

**Why not Azure for hosting, given the job post?** Time. Render + Netlify deploy straight from GitHub in minutes with no billing setup; Azure App Service + Pipelines would be the natural production target and is worth mentioning in the interview as the intended next step — the code itself (Dockerfile, EF Core, clean separation of concerns) ports to Azure App Service's container deploy option without any changes.

## 7. What's deliberately left out of this demo (and why)

Being upfront about this is more credible in an interview than pretending it's finished:
- **Firebase auth / push notifications** — architecture allows for it (see Flutter section), not wired up to save build time.
- **NgRX on the Orders feature** — shown once (Products) as the reference pattern rather than repeated, to spend the available hours on breadth (API + both clients working) over depth on one feature.
- **Azure Pipelines / Azure Functions** — GitHub Actions stands in for Pipelines here; a background job (e.g. a nightly low-stock report) is the natural first Azure Function to add.
- **Automated tests** — none written yet; the priority was a working, demoable path end-to-end first.
