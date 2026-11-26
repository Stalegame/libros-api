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

## Producción (VM lab-back)

```bash
git clone <URL_REPO_API> && cd libros-api
chmod +x deploy-back.sh
./deploy-back.sh <IP_FRONT>
```

El script compila, instala PM2, levanta la API en el puerto 3000 con
`CORS_ORIGIN=http://<IP_FRONT>` y deja el arranque automático configurado.

### Manual

```bash
npm ci && npm run build
sudo npm install -g pm2
PORT=3000 CORS_ORIGIN=http://<IP_FRONT> pm2 start dist/index.js --name libros-api
pm2 save
```

> La API escucha en `0.0.0.0:3000` para recibir tráfico externo en la VM.
> `CORS_ORIGIN` debe coincidir exactamente con el origen del frontend
> (`http://<IP_FRONT>`, sin barra final).
