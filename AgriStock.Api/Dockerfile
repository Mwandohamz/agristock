# Builds and runs the AgriStock API as a container.
# Render (and Azure App Service's container option) can deploy straight from this file —
# no local .NET install needed on the host, it all happens inside the build.

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY AgriStock.Api.csproj ./
RUN dotnet restore
COPY . .
RUN dotnet publish -c Release -o /app

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app
COPY --from=build /app .
EXPOSE 8080
# Render (and most free hosts) assign the port at runtime via $PORT — fall back to 8080 locally.
ENTRYPOINT ["sh", "-c", "ASPNETCORE_URLS=http://0.0.0.0:${PORT:-8080} dotnet AgriStock.Api.dll"]
