# Task Monitor – System Monitoring Tool

## Overview

Task Monitor is a lightweight, containerized system monitoring tool built primarily using **Bash scripting**. It collects key system performance metrics such as CPU, memory, disk, network, and system load, then presents them through **CLI output**, **structured JSON**, and **HTML reports**. The project is designed to run inside **Docker**, ensuring portability, consistency, and ease of deployment across different environments (Linux, WSL, Docker).

The project also supports optional integration with **Libre Hardware Monitor** (running on Windows) to retrieve advanced hardware metrics when available.

---

## Key Features

* CPU usage and load monitoring
* Memory usage (total, used, available)
* Disk usage and filesystem statistics
* Network interface RX/TX monitoring
* System uptime and process count
* JSON-based metric output (API-ready)
* Styled HTML system reports
* Automated data collection using cron jobs
* Dockerized for portability and isolation
* Optional Windows hardware monitoring integration

---

## Project Structure

```
task-monitor/
│
├── scripts/
│   ├── collect-metrics.sh        # Core metrics collection (JSON output)
│   ├── generate-system-report.sh # Generates HTML reports from JSON
│   ├── setup-cron.sh             # Sets up automated cron jobs
│   └── hardware-monitor.sh       # Libre Hardware Monitor integration
│
├── web-dashboard/
│   └── data/
│       └── metrics.json          # Latest collected metrics
│
├── reports/
│   └── system-report.html        # Generated HTML reports
│
├── logs/
│   └── cron.log                  # Cron execution logs
│
├── Dockerfile                    # Docker image definition
├── docker-compose.yml            # Container orchestration
└── README.md                     # Project documentation
```

---

## How the Project Works

### 1. Metrics Collection

The script `collect-metrics.sh` gathers system data directly from Linux kernel sources such as:

* `/proc/stat`, `/proc/meminfo`, `/proc/net/dev`
* Commands like `top`, `df`, `uptime`, `ps`

All collected data is output strictly as **JSON**, making it easy to process, store, or visualize.

---

### 2. HTML Report Generation

The script `generate-system-report.sh`:

* Reads the JSON metrics file
* Uses `jq` to extract values
* Generates a styled HTML report
* Saves the report under `reports/system-report.html`

The report can be opened directly in any web browser.

---

### 3. Automation with Cron

The `setup-cron.sh` script:

* Configures a cron job to run metric collection every minute
* Logs execution output to `logs/cron.log`
* Ensures continuous, unattended monitoring

---

### 4. Docker Integration

Docker provides:

* A consistent runtime environment
* Dependency isolation
* Easy deployment on any machine with Docker installed

The container:

* Runs Ubuntu as a base image
* Executes the monitoring scripts
* Can be managed using `docker-compose`

This ensures the project behaves identically across systems.

---

### 5. Optional Hardware Monitoring (Windows)

When running inside WSL:

* The project attempts to connect to **Libre Hardware Monitor** running on Windows
* Fetches hardware data via HTTP (`data.json`)
* Falls back to sample data if unavailable

This allows safe operation even when hardware APIs are inaccessible.

---

## Setup Instructions

### Run Locally (Linux / WSL)

```bash
chmod +x scripts/*.sh
./scripts/collect-metrics.sh
./scripts/generate-system-report.sh
```

Open the report:

```bash
explorer.exe reports/system-report.html
```

---

### Enable Automated Monitoring

```bash
./scripts/setup-cron.sh
```

Check cron jobs:

```bash
crontab -l
```

View logs:

```bash
tail -f logs/cron.log
```

---

### Run with Docker

```bash
docker-compose up --build
```

This builds and runs the monitoring environment automatically.

---

## Tools & Technologies Used

* **Bash** – Core scripting language
* **Docker & Docker Compose** – Containerization
* **cron** – Task scheduling
* **jq** – JSON parsing and processing
* **curl** – HTTP requests
* **bc** – Floating-point arithmetic
* **HTML/CSS** – Reporting interface

---

## Why Docker?

Docker ensures:

* Portability across systems
* Identical runtime behavior
* Simplified dependency management
* Isolation from host OS

This makes the monitoring tool reliable, reproducible, and easy to deploy.

---

## Possible Improvements

* Live web dashboard with charts
* Historical metric storage (InfluxDB)
* Alerting and notifications
* Support for additional hardware sensors

---

## Author

**Menna,Mohanad,Merna**
Software Engineers

---

## License

This project is for educational and academic purposes.
