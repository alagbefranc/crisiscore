FROM node:20-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy application code (this layer is cached if code doesn't change)
COPY . .

# For development: code is mounted as volume, so this copy is overridden
# For production: code is baked into image and pre-built

# Expose port
EXPOSE 3000

# Default command (can be overridden in docker-compose)
CMD ["npm", "run", "dev"]
