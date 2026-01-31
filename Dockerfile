# ---------- BUILD STAGE ----------
# FROM node:20-alpine AS build
# WORKDIR /src

# COPY package*.json ./
# RUN npm ci

# COPY . .
# RUN npm run build


# ---------- RUNTIME STAGE ----------
# FROM node:20-alpine
# WORKDIR /app

# COPY --from=build /src/package*.json ./
# RUN npm ci --omit=dev

# COPY --from=build /src/dist ./dist

# CMD ["node", "dist/index.html"]

### ABOVE IS FOR BACKEND NODE APP ###
### BELOW IS FOR FRONTEND REACT APP ###

# ---------- BUILD STAGE ----------
FROM node:20-alpine AS build
WORKDIR /src

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build


# ---------- RUNTIME STAGE ----------
FROM nginx:alpine

# Create a non-root user to run nginx for security
RUN addgroup --gid 1001 appgroup && \
    # Create a system user named "appuser" and add them to the "appgroup"
    adduser --disabled-password --uid 1001 -G appgroup appuser

# Remove default nginx static files
RUN rm -rf /usr/share/nginx/html/*

# Copy built frontend
COPY --from=build /src/dist /usr/share/nginx/html

# Nginx normally needs root to write to certain directories
# We grant appuser permission to these specific folders
RUN touch /var/run/nginx.pid && chown -R appuser:appgroup /var/run/nginx.pid /var/cache/nginx /var/log/nginx /etc/nginx/conf.d

# Set the secure default in the image
USER appuser

# Dont export root ports between 1-1024
EXPOSE 10000

CMD ["nginx", "-g", "daemon off;"]
# CMD

## Run with:
# docker build -t react-app .
# docker run -p 3000:80 react-app
# -d for detached mode
# --name to name the container
## Open: http://localhost:3000

# Why not do npm ci --omit=dev in runtime stage?
# Why co we avoid doing npm ci --omit=dev in runtime stage?
# What optimizations can be made to this Dockerfile?
