#!/usr/bin/perl
#
# Script per impostare la password dell'utente sysop in DXSpider
# Utilizzato durante l'inizializzazione del container
#

use strict;
use warnings;

# Check command line arguments
if (@ARGV != 2) {
    print "Usage: $0 <callsign> <password>\n";
    print "Example: $0 IU3QEZ mypassword123\n";
    exit 1;
}

my ($callsign, $password) = @ARGV;

# Validate callsign format
unless ($callsign =~ /^[A-Z0-9\/\-]+$/i) {
    print "Error: Invalid callsign format\n";
    exit 1;
}

# Validate password (minimum 6 characters)
unless (length($password) >= 6) {
    print "Error: Password must be at least 6 characters long\n";
    exit 1;
}

# Convert callsign to uppercase
$callsign = uc($callsign);

print "Setting password for user: $callsign\n";

# Initialize DXSpider libraries path
BEGIN {
    # Try to find spider directory
    my $spider_dir = $ENV{SPIDER_DIR} || '/spider' || '/home/sysop/spider';
    
    if (-d "$spider_dir/perl") {
        unshift @INC, "$spider_dir/perl";
    } elsif (-d "/home/sysop/spider/perl") {
        unshift @INC, "/home/sysop/spider/perl";
    } else {
        print "Error: Cannot find DXSpider perl directory\n";
        exit 1;
    }
}

# Try to use DXSpider modules
eval {
    require DXVars;
    require DXUser;
    require DXUtil;
};

if ($@) {
    print "Warning: Could not load DXSpider modules: $@\n";
    print "Creating simple user entry...\n";
    
    # Create basic user file manually
    my $user_file = "/spider/local_data/users.v3";
    my $user_dir = "/spider/local_data";
    
    # Create directory if it doesn't exist
    unless (-d $user_dir) {
        mkdir $user_dir, 0755 or die "Cannot create $user_dir: $!\n";
    }
    
    # Create or update user entry
    if (open my $fh, '>>', $user_file) {
        # Simple user entry format for DXSpider
        my $time = time;
        print $fh "$callsign^$password^$time^0^0^0^0^0^0^sysop^\n";
        close $fh;
        print "Password set successfully for $callsign in $user_file\n";
        chmod 0644, $user_file;
    } else {
        print "Error: Cannot write to $user_file: $!\n";
        exit 1;
    }
} else {
    # Use DXSpider modules if available
    print "Using DXSpider user management system...\n";
    
    eval {
        my $user = DXUser::get($callsign) || DXUser->new($callsign);
        $user->passwd($password);
        $user->priv(9);  # Set sysop privileges
        $user->put();
        print "Password set successfully for $callsign using DXUser module\n";
    };
    
    if ($@) {
        print "Error setting password via DXUser: $@\n";
        exit 1;
    }
}

print "Setup completed successfully.\n";
print "User $callsign can now login with the configured password.\n";

exit 0;
