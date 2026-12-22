# CKA Lab Tutorial - VirtualBox + Vagrant

This lab creates three Ubuntu 22.04 VMs:

| Node | IP | Role |
|---|---:|---|
| `control1` | `192.168.56.10` | Control plane |
| `worker1` | `192.168.56.11` | Worker |
| `worker2` | `192.168.56.12` | Worker |

Each VM has 2 vCPU and 2 GB RAM. The Vagrantfile stops before `kubeadm init`,
so cluster bootstrapping remains an exam practice exercise.

## Prerequisites

- Oracle VirtualBox 7.x
- Vagrant 2.4 or later
- PowerShell 7 or a compatible PowerShell host
- Approximately 6 GB free RAM and 40 GB free disk

Verify the tools:

```powershell
VBoxManage --version
vagrant --version
$PSVersionTable.PSVersion
```

## Build the lab

```powershell
cd src/cka-lab
vagrant up --provider=virtualbox
.\Test-CkaLabReady.ps1
```

The first build downloads the Ubuntu box and provisions containerd,
kubeadm, kubelet, kubectl, kernel modules, sysctl settings, and swap
configuration.

## Connect

```powershell
vagrant ssh control1
vagrant ssh worker1
vagrant ssh worker2
```

Direct SSH is also available:

```text
vagrant@192.168.56.10
vagrant@192.168.56.11
vagrant@192.168.56.12
```

The lab VM user is `vagrant` with password `vagrant`.

## Save and restore snapshots

Save the clean pre-cluster state:

```powershell
.\Save-CkaSnapshot.ps1
```

Create a named state:

```powershell
.\Save-CkaSnapshot.ps1 m02-pre-upgrade
```

Restore it:

```powershell
.\Restore-CkaSnapshot.ps1 m02-pre-upgrade
```

List or remove snapshots:

```powershell
.\Get-CkaSnapshot.ps1
.\Remove-CkaSnapshot.ps1
.\Remove-CkaSnapshot.ps1 -Prune
```

## Life-cycle commands

```powershell
.\Start-CkaLab.ps1
.\Get-CkaLabStatus.ps1
.\Get-CkaConnectionInfo.ps1
.\Stop-CkaLab.ps1
vagrant reload
vagrant provision
vagrant destroy -f
```

Use `vagrant halt` or `.\Stop-CkaLab.ps1` for a clean shutdown. Use
`vagrant destroy -f` only when you want to delete the VMs and their disks.
