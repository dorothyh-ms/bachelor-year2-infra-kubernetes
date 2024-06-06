### BUILD

# Base image
FROM node:18 as builder

# Setup workdir
WORKDIR /build


# Copy client code
COPY . .

# Install dependencies
RUN npm install


# Build client code
RUN npm run build



### PRODUCTION

FROM ubuntu:22.04

WORKDIR /usr/app

RUN apt-get update && apt-get install -y nginx
RUN apt-get install -y nodejs
RUN apt-get install -y npm


COPY --from=builder /build/dist .
COPY --from=builder /build/package.json .
COPY --from=builder /build/package-lock.json .
COPY --from=builder /build/nginx.conf /etc/nginx


RUN npm install

RUN rm -r /var/www/html
RUN cp -a . /var/www/html


EXPOSE 3000



