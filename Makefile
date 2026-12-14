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
	@echo "Creating directory tree..."
	@mkdir -p /home/${USER}/data/mariadb
	@mkdir -p /home/${USER}/data/wordpress
	@echo "Docker compose..."
	@docker compose --file srcs/docker-compose.yml up --build --detach

down:
	@echo "Now you see me..."
	@docker compose --file srcs/docker-compose.yml down
	@echo "...now you don't!"

re: fclean all

# Debug purposes
list:
	@echo "Docker Images:"
	@docker image list

clean:
	@echo "Nuking it from the orbit!"
	@docker compose --file srcs/docker-compose.yml down --volumes

# System prune is basically a NUCLEAR cleanup of docker's objects
fclean: clean
	@echo "Cleaning directory tree..."
	@sudo rm -rf /home/${USER}/data/wordpress
	@sudo rm -rf /home/${USER}/data/mariadb
	@sudo rm -rf /home/${USER}/data
	@docker system prune -af

.PHONY: all up down re list clean fclean
