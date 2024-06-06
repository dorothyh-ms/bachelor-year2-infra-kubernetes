### BUILD

# Base image
FROM node:18 as builder

# Setup workdir
WORKDIR /build


# Copy api code
COPY . .

# Install dependencies
RUN npm install


# Build api code
RUN npm run build




### PRODUCTION

FROM node:18

WORKDIR /usr/app

COPY --from=builder /build/dist .
COPY --from=builder /build/package.json .
COPY --from=builder /build/package-lock.json .


RUN npm install


# Run api server
EXPOSE 8090

CMD node index.js




