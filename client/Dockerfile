FROM node:18

WORKDIR /usr/app

# Copy client code
COPY . .

RUN apt-get update && apt-get install -y apache2 
RUN apt-get install -y npm

RUN npm install

ENV APACHE_LOG_DIR /var/log/apache2
# Launch apache2 server in the foreground
ENTRYPOINT ["/usr/sbin/apache2ctl", "-DFOREGROUND"]



EXPOSE 80
