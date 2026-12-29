# Builds and runs the AgriStock API as a container.
# Written to work when the build context is the REPO ROOT (Render's manual
# "New Web Service" wizard defaults to this, rather than the AgriStock.Api
# subfolder), with dockerfilePath set to AgriStock.Api/Dockerfile.

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY AgriStock.Api/AgriStock.Api.csproj AgriStock.Api/
RUN dotnet restore AgriStock.Api/AgriStock.Api.csproj
COPY AgriStock.Api/ AgriStock.Api/
RUN dotnet publish AgriStock.Api/AgriStock.Api.csproj -c Release -o /app

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app
COPY --from=build /app .
EXPOSE 8080
# Render (and most free hosts) assign the port at runtime via $PORT — fall back to 8080 locally.
ENTRYPOINT ["sh", "-c", "ASPNETCORE_URLS=http://0.0.0.0:${PORT:-8080} dotnet AgriStock.Api.dll"]
