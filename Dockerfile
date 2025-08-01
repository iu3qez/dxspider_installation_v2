# DXSpider Mojo Docker Container
FROM ubuntu:24.04

# Set non-interactive mode for apt
ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y \
        perl \
        libtimedate-perl \
        libnet-telnet-perl \
        libcurses-perl \
        libdigest-sha-perl \
        libdata-dumper-simple-perl \
        git \
        libjson-perl \
        libmojolicious-perl \
        libdata-structure-util-perl \
        libmath-round-perl \
        libev-perl \
        libjson-xs-perl \
        build-essential \
        procps \
        libnet-cidr-lite-perl \
        curl \
        libdbd-mysql-perl && \
    # Try to install libdbd-mariadb-perl if available (newer Ubuntu/Debian versions)
    (apt-get install -y libdbd-mariadb-perl 2>/dev/null || echo "libdbd-mariadb-perl not available, using libdbd-mysql-perl instead") && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install cpanminus and additional Perl modules
RUN curl -L https://cpanmin.us | perl - App::cpanminus && \
    cpanm EV Mojolicious JSON JSON::XS Data::Structure::Util Math::Round --force

# Create sysop user and spider group
RUN groupadd -g 251 spider && \
    useradd -m -s /bin/bash -G spider sysop && \
    usermod -aG spider root

# Create symbolic link for spider directory
RUN ln -s /home/sysop/spider /spider

# Set working directory
WORKDIR /home/sysop

# Switch to sysop user for spider installation
USER sysop

# Clone DXSpider repository and setup mojo branch
RUN git clone git://scm.dxcluster.org/scm/spider && \
    cd spider && \
    git reset --hard && \
    git pull && \
    git checkout --track -b mojo origin/mojo

# Set proper permissions and create required directories
RUN chown -R sysop:spider /home/sysop/spider && \
    find /home/sysop/spider -type d -exec chmod 2775 {} \; && \
    find /home/sysop/spider -type f -exec chmod 775 {} \; && \
    mkdir -p /spider/local && \
    mkdir -p /spider/local_cmd

# Copy configuration templates
RUN cp /spider/perl/DXVars.pm.issue /spider/local/DXVars.pm && \
    cp /spider/perl/Listeners.pm /spider/local/Listeners.pm && \
    sed -i '17s/#//' /spider/local/Listeners.pm

# Switch back to root for final setup
USER root

# Create console and debug command links (after spider exists)
RUN ln -s /spider/perl/console.pl /usr/local/bin/dx && \
    ln -s /spider/perl/*dbg /usr/local/bin/

# Copy entrypoint and healthcheck scripts
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY healthcheck.sh /usr/local/bin/healthcheck.sh
COPY set_password.pl /usr/local/bin/set_password.pl
RUN chmod +x /usr/local/bin/entrypoint.sh && \
    chmod +x /usr/local/bin/healthcheck.sh && \
    chmod +x /usr/local/bin/set_password.pl

# Expose DXSpider ports
EXPOSE 8080 7300

# Set entrypoint
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# Default command
CMD ["/usr/bin/perl", "-w", "/spider/perl/cluster.pl"]
