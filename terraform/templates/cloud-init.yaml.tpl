#cloud-config

# Utente di deployment
users:
  - name: ${username}
    groups: sudo
    shell: /bin/bash
    sudo: ['ALL=(ALL) NOPASSWD:ALL']
    ssh_authorized_keys:
      - ${ssh_public_key}

# Aggiornamento pacchetti
package_update: true
package_upgrade: true
package_reboot_if_required: true

# Pacchetti da installare
packages:
  - python3
  - python3-pip
  - python3-venv
  - curl
  - wget
  - git
  - ufw
  - htop
  - tmux
  - dnsutils

# Configurazioni di sistema
write_files:
  - path: /etc/sysctl.d/99-k3s.conf
    content: |-
      net.ipv4.ip_forward=1
      net.bridge.bridge-nf-call-iptables=1
      net.bridge.bridge-nf-call-ip6tables=1
      fs.inotify.max_user_watches=1048576
    owner: root:root
    permissions: '0644'

  - path: /etc/systemd/system/disable-swap.service
    content: |-
      [Unit]
      Description=Disable swap services for k3s compatibility
      
      [Service]
      Type=oneshot
      ExecStart=/sbin/swapoff -a
      RemainAfterExit=true
      
      [Install]
      WantedBy=multi-user.target
    owner: root:root
    permissions: '0644'

# Comandi da eseguire al primo avvio
runcmd:
  - systemctl daemon-reload
  
  # Disabilita swap
  - systemctl enable disable-swap.service
  - systemctl start disable-swap.service
  
  # Applica sysctl
  - sysctl -p /etc/sysctl.d/99-k3s.conf
  
  # Configura sudoers per l'utente
  - echo "${username} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${username}
  - chmod 0440 /etc/sudoers.d/${username}
  
  # Disabilita login root
  - sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
  - sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
  - systemctl restart sshd
  
  # Configura firewall base
  - ufw default deny incoming
  - ufw default allow outgoing
  - ufw allow 22
  - ufw allow 6443
  - ufw allow 80
  - ufw allow 443
  - ufw --force enable
  
  # Pulizia finale
  - apt-get clean
  - rm -rf /var/lib/apt/lists/*

# Finalizza
final_message: "Cloud-init completato per ${username} su ${hostname} - ora pronto per k3s"
power_state:
  mode: reboot
  condition: true