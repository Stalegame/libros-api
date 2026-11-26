# libros-api

Backend del Catálogo de Libros. **Node.js 22 + Express + TypeScript**.
Los datos persisten en `data/libros.json` (no se usa base de datos).

## Requisitos

- Node.js 22 LTS y npm

## Desarrollo local (Consola 1)

```bash
npm install
npm run dev        # API en http://localhost:3000
```

Prueba la API sola: <http://localhost:3000/api/libros>

## Scripts

| Comando | Qué hace |
| --- | --- |
| `npm run dev` | Ejecuta con `tsx watch` (recarga automática) |
| `npm run build` | Compila TypeScript a `dist/` |
| `npm start` | Ejecuta `dist/index.js` |

## Endpoints

| Método | Ruta | Respuesta |
| --- | --- | --- |
| GET | `/api/health` | 200 `{ "status": "ok" }` |
| GET | `/api/libros` | 200 arreglo de libros |
| GET | `/api/libros/:id` | 200 un libro, o 404 |
| POST | `/api/libros` | 201 libro creado (body: `titulo`, `autor`, `anio`), o 400 |

## Producción local con PM2

```bash
npm install
npm run build
npm install -g pm2

# Linux / macOS
PORT=3000 CORS_ORIGIN=http://localhost pm2 start dist/index.js --name libros-api

# Windows PowerShell
$env:PORT="3000"; $env:CORS_ORIGIN="http://localhost"; pm2 start dist/index.js --name libros-api

pm2 save
pm2 status
```

> La API escucha en `0.0.0.0:3000` para recibir tráfico externo.
> `CORS_ORIGIN` debe coincidir exactamente con el origen del frontend, sin barra final.

## Despliegue gratis en Render

1. En <https://render.com> → **New → Web Service** → conecta este repositorio.
2. **Build Command:** `npm install && npm run build`
3. **Start Command:** `npm start`
4. **Instance Type:** `Free`
5. **Environment → Add Environment Variable:**
   - `CORS_ORIGIN` = URL del frontend (ej. `https://libros-web.onrender.com`), **sin barra final**.
6. **Create Web Service**.

> En el plan gratuito el disco es efímero: los libros creados se mantienen
> mientras la instancia está encendida, pero se reinician al redeploy o tras
> inactividad. Para la demo del laboratorio es suficiente.

## Despliegue en una VM Linux (opcional)

```bash
git clone <URL_REPO_API> && cd libros-api
chmod +x deploy-back.sh
./deploy-back.sh <IP_FRONT>
```
