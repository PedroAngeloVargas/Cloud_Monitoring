FROM php:8.2-apache                                                          
                                           
COPY ./php/index.php /var/www/html/   

COPY ./php/conexao.php /var/www/html/

COPY ./.env /var/www/html/

RUN apt-get update -y && apt-get upgrade -y

RUN apt-get install -y \
    default-mysql-client \
    libzip-dev \
    zip \
    unzip


RUN docker-php-ext-install pdo pdo_mysql zip

RUN addgroup --system ops && adduser --system --ingroup ops user

RUN chown -R user:ops /var/www/html/

USER user
                                                                                      
EXPOSE 80

EXPOSE 443