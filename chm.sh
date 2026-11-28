#!/bin/bash

ls -l


printf "\nEnter name :"
read -r name
printf "\n(4-read)+(2-write)+(1-exec) = 7\n"
printf "user:group:other = 777\n"
printf "\nEnter permissions [i.e 777] :"
read -r permission

if chmod "$permission" "$name"; then
    printf "\n"
    printf "++++++++++ CHANGES MADE FOR $name ++++++++++\n\n"
    ls -l
else
    printf "\n Operation not permitted, you don't own the file\n"
fi
