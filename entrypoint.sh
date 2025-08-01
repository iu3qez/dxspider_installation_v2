#!/bin/bash

# DXSpider Docker Entrypoint Script
set -e

echo "==============================================================="
echo "      DXSpider Mojo Container Starting"
echo "==============================================================="

# Function to update DXVars.pm with environment variables
update_dxvars() {
    local dxvars_file="/spider/local/DXVars.pm"
    
    if [ -f "$dxvars_file" ]; then
        echo "Updating DXVars.pm with environment variables..."
        
        # Update cluster callsign
        if [ -n "$DXCALL" ]; then
            echo "Setting cluster callsign to: $DXCALL"
            sed -i "s/mycall =.*/mycall = \"$DXCALL\";/" "$dxvars_file"
        fi
        
        # Update personal callsign
        if [ -n "$SELFCALL" ]; then
            echo "Setting personal callsign to: $SELFCALL"
            sed -i "s/myalias =.*/myalias = \"$SELFCALL\";/" "$dxvars_file"
        fi
        
        # Update name
        if [ -n "$MYNAME" ]; then
            echo "Setting name to: $MYNAME"
            sed -i "s/myname =.*/myname = \"$MYNAME\";/" "$dxvars_file"
        fi
        
        # Update email
        if [ -n "$EMAIL" ]; then
            echo "Setting email to: $EMAIL"
            sed -i "s/myemail =.*/myemail = \"$EMAIL\";/" "$dxvars_file"
        fi
        
        # Update locator
        if [ -n "$MYLOCATOR" ]; then
            echo "Setting locator to: $MYLOCATOR"
            sed -i "s/mylocator =.*/mylocator = \"$MYLOCATOR\";/" "$dxvars_file"
        fi
        
        # Update QTH
        if [ -n "$MYQTH" ]; then
            echo "Setting QTH to: $MYQTH"
            sed -i "s/myqth =.*/myqth = \"$MYQTH\";/" "$dxvars_file"
        fi
        
        echo "DXVars.pm updated successfully"
    else
        echo "Warning: DXVars.pm not found at $dxvars_file"
    fi
}

# Function to create sysop user if not exists
create_sysop_user() {
    echo "Creating basic sysop user configuration..."
    
    # Check if spider directory exists and has content
    if [ ! -d "/home/sysop/spider" ] || [ -z "$(ls -A /home/sysop/spider 2>/dev/null)" ]; then
        echo "Spider directory is empty, cloning DXSpider repository..."
        su - sysop -c "
            cd /home/sysop && 
            git clone git://scm.dxcluster.org/scm/spider && 
            cd spider && 
            git reset --hard && 
            git pull && 
            git checkout --track -b mojo origin/mojo
        "
    else
        echo "Spider directory found with content, using existing repository"
    fi
    
    # Ensure we're in the spider directory and it exists
    if [ -d "/home/sysop/spider" ] && [ -f "/home/sysop/spider/perl/create_sysop.pl" ]; then
        # Create basic user file
        su - sysop -c "cd /home/sysop/spider && ./perl/create_sysop.pl" || echo "Sysop user creation failed or already exists"
        
        # Set password for sysop user if provided
        if [ -n "$SYSOP_PASSWORD" ] && [ -n "$SELFCALL" ]; then
            echo "Setting password for sysop user $SELFCALL..."
            # Use our custom password setting script
            /usr/local/bin/set_password.pl "$SELFCALL" "$SYSOP_PASSWORD" || \
            echo "Password setting failed - can be set manually via telnet console"
        fi
    else
        echo "Error: Spider directory or create_sysop.pl not found after setup"
        return 1
    fi
}

# Function to setup initial configuration
setup_initial_config() {
    echo "Setting up initial configuration..."
    
    # Create required directories
    mkdir -p /spider/local /spider/local_cmd /spider/local_data
    
    # Copy configuration files if they don't exist
    if [ ! -f "/spider/local/DXVars.pm" ] && [ -f "/home/sysop/spider/perl/DXVars.pm.issue" ]; then
        echo "Creating initial DXVars.pm..."
        cp /home/sysop/spider/perl/DXVars.pm.issue /spider/local/DXVars.pm
        chown sysop:spider /spider/local/DXVars.pm
    fi
    
    if [ ! -f "/spider/local/Listeners.pm" ] && [ -f "/home/sysop/spider/perl/Listeners.pm" ]; then
        echo "Creating initial Listeners.pm..."
        cp /home/sysop/spider/perl/Listeners.pm /spider/local/Listeners.pm
        sed -i '17s/#//' /spider/local/Listeners.pm
        chown sysop:spider /spider/local/Listeners.pm
    fi
}

# Function to setup permissions
setup_permissions() {
    echo "Setting up permissions..."
    
    # Ensure directories exist
    mkdir -p /home/sysop/spider /spider/local /spider/local_cmd /spider/local_data
    mkdir -p /home/sysop/spider/connect
    
    # Ensure proper ownership
    chown -R sysop:spider /home/sysop/spider /spider/local /spider/local_cmd /spider/local_data 2>/dev/null || true
    
    # Set proper permissions if spider directory has content
    if [ -d "/home/sysop/spider" ] && [ "$(ls -A /home/sysop/spider 2>/dev/null)" ]; then
        find /home/sysop/spider -type d -exec chmod 2775 {} \; 2>/dev/null || true
        find /home/sysop/spider -type f -exec chmod 775 {} \; 2>/dev/null || true
    fi
}

# Function to check if this is first run
is_first_run() {
    [ ! -f "/spider/local_data/.initialized" ]
}

# Main initialization
main() {
    echo "Initializing DXSpider container..."
    
    # Set timezone if specified
    if [ -n "$TIMEZONE" ]; then
        echo "Setting timezone to: $TIMEZONE"
        ln -snf /usr/share/zoneinfo/$TIMEZONE /etc/localtime
        echo $TIMEZONE > /etc/timezone
    fi
    
    # Setup permissions
    setup_permissions
    
    # Check if this is the first run
    if is_first_run; then
        echo "First run detected - performing initial setup..."
        
        # Setup initial configuration
        setup_initial_config
        
        # Update configuration
        update_dxvars
        
        # Create sysop user
        create_sysop_user
        
        # Mark as initialized
        touch /spider/local_data/.initialized
        chown sysop:spider /spider/local_data/.initialized
        
        echo "Initial setup completed"
    else
        echo "Container already initialized - updating configuration..."
        update_dxvars
    fi
    
    echo "==============================================================="
    echo "      Configuration Summary:"
    echo "      Cluster Call: ${DXCALL:-Not Set}"
    echo "      Personal Call: ${SELFCALL:-Not Set}"
    echo "      Name: ${MYNAME:-Not Set}"
    echo "      Email: ${EMAIL:-Not Set}"
    echo "      Locator: ${MYLOCATOR:-Not Set}"
    echo "      QTH: ${MYQTH:-Not Set}"
    echo "==============================================================="
    
    # Check if we should run the cluster
    if [ "$1" = "/usr/bin/perl" ] && [ "$2" = "-w" ] && [ "$3" = "/spider/perl/cluster.pl" ]; then
        echo "Starting DXSpider cluster as sysop user..."
        cd /spider
        exec su - sysop -c "/usr/bin/perl -w /spider/perl/cluster.pl"
    else
        # Execute the provided command
        exec "$@"
    fi
}

# Run main function
main "$@"
