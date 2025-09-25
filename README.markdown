# Task 3: Infrastructure as Code (IaC) with Terraform

   This project demonstrates provisioning a local Docker container running Nginx using Terraform, following the principles of Infrastructure as Code (IaC). The setup includes a custom `index.html` page served by Nginx and a Docker volume for data persistence.

   ## Objective
   Provision a Docker container using Terraform to:
   - Run an Nginx web server.
   - Serve a custom `index.html` page from a host directory.
   - Use a Docker volume for persistent storage.
   - Generate execution logs for Terraform commands.

   ## Tools
   - **Terraform**: For defining and provisioning infrastructure.
   - **Docker**: For running the Nginx container.

   ## Prerequisites
   - **Docker**: Installed and running, with the daemon accessible via `unix:///var/run/docker.sock`.
   - **Terraform**: Installed (version 1.5+ recommended).
   - **Operating System**: Linux (tested on Ubuntu). For other OS, ensure Docker and Terraform are configured appropriately.
   - **Permissions**: Ability to run Docker commands (e.g., user in the `docker` group or using `sudo`).

   ## Directory Structure
   ```
   terraform-docker-task/
   ├── main.tf
   ├── provider.tf
   ├── html/
   │   └── index.html
   ├── execution_logs/
   │   ├── init.log
   │   ├── plan.log
   │   ├── apply.log
   │   ├── state_list.log
   │   ├── state_nginx.log
   │   ├── destroy.log
   ├── README.md
   ```

   ## Files Description
   - **main.tf**: Terraform configuration defining the Docker container, a Docker volume (`nginx_data`), and an Nginx container with mounts for the custom `index.html` and persistent volume.
   - **html/index.html**: Custom HTML page served by Nginx.
   - **execution_logs/**: Contains logs from Terraform commands (`init`, `plan`, `apply`, `state`, `destroy`).
   - **README.md**: This file, explaining the setup and execution steps.

   ## Setup Instructions
   1. **Clone or Prepare the Directory**:
      - Ensure the directory structure matches the one above.
      - Place `main.tf` and `html/index.html` in the correct locations.

   2. **Install Prerequisites**:
      - Install Docker:
        ```bash
        sudo apt-get update
        sudo apt-get install -y docker.io
        sudo systemctl start docker
        sudo systemctl enable docker
        ```
      - Add your user to the `docker` group (optional, to avoid `sudo` for Docker commands):
        ```bash
        sudo usermod -aG docker $USER
        ```
        Log out and back in for the group change to take effect.
      - Install Terraform:
        ```bash
        wget -O- https://apt.releases.hashicorp.com/gpg | sudo apt-key add -
        sudo apt-add-repository "deb [arch=amd64] https://apt.releases.hashicorp.com $(lsb_release -cs) main"
        sudo apt-get update
        sudo apt-get install terraform
        ```

   3. **Verify Docker Daemon**:
      ```bash
      docker info
      ```
      Ensure the Docker daemon is running and accessible.

   ## Execution Steps
   Navigate to the `terraform-docker-task` directory:
   ```bash
   cd ~/terraform-docker-task
   ```

   1. **Initialize Terraform**:
      ```bash
      terraform init
      ```
      This downloads the Docker provider and initializes the working directory. Output is saved to `execution_logs/init.log`.

   2. **Plan the Infrastructure**:
      ```bash
      terraform plan > execution_logs/plan.log
      ```
      This previews the resources to be created (`docker_volume.nginx_data` and `docker_container.nginx`).

   3. **Apply the Configuration**:
      ```bash
      terraform apply -auto-approve > execution_logs/apply.log
      ```
      This creates:
      - A Docker volume (`nginx_data`) mounted at `/var/www` for persistent storage.
      - An Nginx container (`nginx_container`) serving `index.html` from the host’s `html` directory at `/usr/share/nginx/html`, accessible on port `8080`.

   4. **Verify the Setup**:
      - Check the running container:
        ```bash
        docker ps
        ```
        Look for `nginx_container`.
      - Access the custom webpage:
        ```bash
        curl http://localhost:8081
        ```
        Or open `http://localhost:8081` in a browser to see the custom `index.html` ("Hello from Custom Nginx Page!").
      - Test volume persistence:
        ```bash
        docker exec nginx_container sh -c "echo 'Test persistence' > /var/www/test.txt"
        terraform apply -auto-approve
        docker exec nginx_container cat /var/www/test.txt
        ```
        The file `test.txt` should persist across container recreations.

   5. **Inspect Terraform State**:
      ```bash
      terraform state list > execution_logs/state_list.log
      terraform state show docker_container.nginx > execution_logs/state_nginx.log
      ```
      This confirms the resources (`docker_volume.nginx_data`, `docker_container.nginx`) are tracked.

   6. **Destroy the Infrastructure**:
      ```bash
      terraform destroy -auto-approve > execution_logs/destroy.log
      ```
      This removes the container and volume.

   ## Deliverables
   - **main.tf**: Terraform configuration for the Docker provider, volume, and Nginx container.
   - **execution_logs/**:
     - `init.log`: Output of `terraform init`.
     - `plan.log`: Output of `terraform plan`.
     - `apply.log`: Output of `terraform apply`.
     - `state_list.log`: Output of `terraform state list`.
     - `state_nginx.log`: Output of `terraform state show docker_container.nginx`.
     - `destroy.log`: Output of `terraform destroy`.

   ## Troubleshooting
   - **Docker Daemon Access**:
     If `terraform apply` fails with a Docker connection error, ensure the daemon is running:
     ```bash
     sudo systemctl start docker
     ```
   - **File Not Found in Volume**:
     If `/var/www/test.txt` is missing, recreate it:
     ```bash
     docker exec nginx_container sh -c "echo 'Test persistence' > /var/www/test.txt"
     ```
     Verify persistence after recreating the container.
   - **Permissions**:
     Ensure the `html` directory is readable:
     ```bash
     chmod -R 755 html
     ```
     For volume access on the host:
     ```bash
     sudo chmod -R 777 /var/lib/docker/volumes/nginx_data/_data
     ```

   ## Outcome
   This project demonstrates:
   - Provisioning a Docker container using Terraform (IaC).
   - Managing infrastructure lifecycle with `init`, `plan`, `apply`, `state`, and `destroy`.
   - Serving a custom webpage with Nginx.
   - Using a Docker volume for data persistence.

   