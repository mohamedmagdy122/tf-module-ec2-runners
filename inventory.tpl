[runners]
%{ for ip in runner_ips ~}
${ip} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/runners_key.pem
%{ endfor ~}
