# Home SOC Lab – Active Directory + Wazuh SIEM

> Work in progress

A home lab that simulates a small company network: an Active Directory domain, a Windows 11 workstation,
a Wazuh SIEM server and a Kali Linux machine for attack simulation. I build the environment, harden it,
attack it and detect the attacks in Wazuh.

## Lab overview

| VM | OS | Role |
|---|---|---|
| DC01 | Windows Server 2025 | Domain controller (`lab.local`), DNS, GPO |
| WS01 | Windows 11 Enterprise | Domain workstation with Sysmon and Wazuh agent |
| WAZUH | Ubuntu Server 24.04 | Wazuh manager, indexer and dashboard |
| KALI | Kali Linux | Attack simulation |

All VMs run in an isolated virtual network (`10.0.10.0/24`). All users and data in this repository are fictional.

## Repository structure

- `docs/` – setup notes and screenshots
- `scripts/` – PowerShell scripts for AD setup and helpdesk tasks
- `wazuh-rules/` – custom detection rules
- `incidents/` – incident reports for each attack scenario
