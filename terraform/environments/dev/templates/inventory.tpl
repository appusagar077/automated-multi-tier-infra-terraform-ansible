[bastion]
bastion ansible_host=${bastion_ip} ansible_user=ubuntu

[app]
%{ for idx, ip in app_ips ~}
app-${idx + 1} ansible_host=${ip} ansible_user=ubuntu
%{ endfor ~}

[monitoring]
monitoring ansible_host=${monitoring_ip} ansible_user=ubuntu

[app:vars]
ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p -q ubuntu@${bastion_ip}"'

[monitoring:vars]
ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p -q ubuntu@${bastion_ip}"'
