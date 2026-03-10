#!/bin/bash

# Update the package index
sudo apt update -y

# Install Python & Git
sudo apt install python3 python3-pip git -y

# Install Node.js
curl -sL https://deb.nodesource.com/setup_14.x | sudo bash -
sudo apt install nodejs -y

# Create app directory
sudo mkdir -p /var/www/application_folder
cd /var/www/application_folder

#install flask and express
sudo pip3 install flask

# Copy application files
sudo cp /home/ubuntu/app.py /var/www/application_folder/
sudo cp /home/ubuntu/server.js /var/www/application_folder/

# Start the Flask application
sudo nohup python3 /var/www/application_folder/app.py > flask.log 2>&1 &

# Install express
sudo npm install express
# Start the Express application
sudo nohup node /var/www/application_folder/server.js > express.log 2>&1 &

# Start applications
nohup python3 /var/www/application_folder/app.py &
nohup node /var/www/application_folder/server.js &