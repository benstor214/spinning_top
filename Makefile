# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: bstorck <marvin@42.fr>                     +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/11/27 20:56:32 by bstorck           #+#    #+#              #
#    Updated: 2026/11/27 20:56:33 by bstorck          ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

all: up

up:
	@echo "-- Building Containers --"
	@mkdir -p /home/${USER}/data/wordpress
	@mkdir -p /home/${USER}/data/mariadb
	@docker compose -f srcs/docker-compose.yml up --build -d

down:
	@echo "-- The Containers Are Gooooone --"
	@docker compose -f srcs/docker-compose.yml down

re: fclean all

# Debug purposes
list: 
	@echo "-- Docker Image List --"
	@docker image list

clean:
	@echo "-- Boom boom --"
	@docker compose -f srcs/docker-compose.yml down -v

# System prune is basically a NUCLEAR cleanup of docker's objects
fclean: clean
	@sudo rm -rf /home/${USER}/data/mariadb
	@sudo rm -rf /home/${USER}/data/wordpress
	@sudo rm -rf /home/${USER}/data
	@docker system prune -af 

.PHONY: all down re clean fclean list
