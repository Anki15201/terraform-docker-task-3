
# Create a Docker volume for persistent data
resource "docker_volume" "nginx_data" {
  name = "nginx_data"
}

# Run Nginx container
resource "docker_container" "nginx" {
  name  = "nginx_container"
  image = "nginx:latest"
  
  ports {
    internal = 80
    external = 8081
  }

  # Mount the Docker volume for persistent data 
  volumes {
    volume_name    = docker_volume.nginx_data.name
    container_path = "/var/www"
    read_only      = false
  }

  # Mount the custom index.html
  volumes {
    host_path      = abspath("${path.module}/html")
    container_path = "/usr/share/nginx/html"
    read_only      = true
  }

  # Ensure container restarts 
  restart = "unless-stopped"
}