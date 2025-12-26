// Chart instances
let charts = {};
let updateInterval;

// Initialize dashboard
async function initializeDashboard() {
    console.log('Initializing dashboard...');
    
    // Initialize charts
    initializeCharts();
    
    // Load initial data
    await updateDashboard();
    
    // Set up auto-refresh every 5 seconds
    updateInterval = setInterval(updateDashboard, 5000);
}

// Initialize charts
function initializeCharts() {
    const options = {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
            legend: { display: false }
        },
        scales: {
            y: {
                beginAtZero: true,
                max: 100,
                ticks: {
                    callback: value => value + '%'
                }
            },
            x: { display: false }
        }
    };

    // CPU Chart
    const cpuCtx = document.getElementById('cpu-chart').getContext('2d');
    charts.cpu = new Chart(cpuCtx, {
        type: 'line',
        data: {
            labels: [],
            datasets: [{
                data: [],
                borderColor: '#FF6384',
                backgroundColor: 'rgba(255, 99, 132, 0.1)',
                tension: 0.4,
                fill: true
            }]
        },
        options: options
    });

    // Memory Chart
    const memCtx = document.getElementById('memory-chart').getContext('2d');
    charts.memory = new Chart(memCtx, {
        type: 'line',
        data: {
            labels: [],
            datasets: [{
                data: [],
                borderColor: '#36A2EB',
                backgroundColor: 'rgba(54, 162, 235, 0.1)',
                tension: 0.4,
                fill: true
            }]
        },
        options: options
    });

    // Disk Chart
    const diskCtx = document.getElementById('disk-chart').getContext('2d');
    charts.disk = new Chart(diskCtx, {
        type: 'line',
        data: {
            labels: [],
            datasets: [{
                data: [],
                borderColor: '#FFCE56',
                backgroundColor: 'rgba(255, 206, 86, 0.1)',
                tension: 0.4,
                fill: true
            }]
        },
        options: options
    });
}

// Update charts with new data
function updateChartData(chart, value) {
    const maxPoints = 10;
    
    if (chart.data.labels.length >= maxPoints) {
        chart.data.labels.shift();
        chart.data.datasets[0].data.shift();
    }
    
    chart.data.labels.push('');
    chart.data.datasets[0].data.push(value);
    chart.update();
}

// Format bytes to human readable
function formatBytes(bytes) {
    if (!bytes || bytes === 0) return '0 B';
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

// Fetch and update dashboard data
async function updateDashboard() {
    try {
        const response = await fetch('data/metrics.json?t=' + new Date().getTime());
        
        if (!response.ok) {
            throw new Error('Failed to fetch data');
        }
        
        const data = await response.json();
        
        // Update timestamp
        document.getElementById('last-update').textContent = 
            `Last update: ${new Date().toLocaleTimeString()}`;
        
        document.getElementById('update-time').textContent = 
            `Last collection: ${data.metadata?.collection_time_human || data.timestamp || 'Unknown'}`;
        
        // Update CPU
        const cpuValue = parseFloat(data.system?.cpu?.usage_percent || data.system?.cpu_usage || 0);
        document.getElementById('cpu-value').textContent = cpuValue.toFixed(1) + '%';
        updateChartData(charts.cpu, cpuValue);
        
        // Update Memory
        const memPercent = parseFloat(data.system?.memory?.usage_percent || data.system?.memory_usage || 0);
        document.getElementById('memory-value').textContent = memPercent.toFixed(1) + '%';
        document.getElementById('mem-used').textContent = data.system?.memory?.used_gb || '--';
        document.getElementById('mem-total').textContent = data.system?.memory?.total_gb || '--';
        updateChartData(charts.memory, memPercent);
        
        // Update Disk
        const diskValue = parseFloat(data.system?.disk?.usage_percent || data.system?.disk_usage || 0);
        document.getElementById('disk-value').textContent = diskValue + '%';
        updateChartData(charts.disk, diskValue);
        
        // Update Load
        const loadAvg = data.system?.system?.load_average || data.system?.load_average || '--';
        document.getElementById('load-value').textContent = loadAvg.split(',')[0]?.trim() || '--';
        
        // Update Alerts
        updateAlerts(data.alerts || []);
        
        // Update Hardware Sensors
        updateHardwareData(data.hardware);
        
        // Update connection status
        const hardwareStatus = data.status?.hardware_collection || 'unknown';
        const statusElem = document.getElementById('connection-status');
        
        if (hardwareStatus === 'connected') {
            statusElem.textContent = 'Connected to Hardware Monitor';
            statusElem.className = 'status-ok';
        } else if (hardwareStatus === 'disconnected') {
            statusElem.textContent = 'Hardware Monitor Disconnected';
            statusElem.className = 'status-warning';
        } else {
            statusElem.textContent = 'Connection Error';
            statusElem.className = 'status-error';
        }
        
    } catch (error) {
        console.error('Error updating dashboard:', error);
        document.getElementById('connection-status').textContent = 'Connection Error';
        document.getElementById('connection-status').className = 'status-error';
    }
}

// Update alerts section
function updateAlerts(alerts) {
    const container = document.getElementById('alerts-container');
    
    if (!alerts || alerts.length === 0) {
        container.innerHTML = '<div class="no-alerts">No alerts at this time</div>';
        return;
    }
    
    container.innerHTML = alerts.map(alert => 
        `<div class="alert-item">
            <i class="fas fa-exclamation-triangle"></i> ${alert}
        </div>`
    ).join('');
}

// Update hardware sensors display
function updateHardwareData(hardware) {
    const container = document.getElementById('hardware-container');
    
    if (!hardware || !hardware.components || hardware.components.length === 0) {
        container.innerHTML = `
            <div class="loading">
                <i class="fas fa-exclamation-triangle"></i><br>
                ${hardware?.message || 'No hardware data available'}
            </div>`;
        return;
    }
    
    let html = '';
    
    hardware.components.forEach(component => {
        if (component.sensors && component.sensors.length > 0) {
            html += `<div class="hardware-item">
                <h4><i class="fas fa-microchip"></i> ${component.type}</h4>`;
            
            component.sensors.forEach(sensor => {
                html += `<div class="sensor-row">
                    <span class="sensor-name">${sensor.name}</span>
                    <span class="sensor-value">${sensor.value || 'N/A'} ${sensor.unit || ''}</span>
                </div>`;
            });
            
            html += '</div>';
        }
    });
    
    if (html) {
        container.innerHTML = html;
    } else {
        container.innerHTML = `
            <div class="loading">
                <i class="fas fa-spinner fa-spin"></i><br>
                Loading hardware data...
            </div>`;
    }
}
// Start the dashboard when page loads
document.addEventListener('DOMContentLoaded', initializeDashboard);