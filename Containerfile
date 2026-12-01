FROM registry.access.redhat.com/ubi10/ubi:latest

# Install Node.js and npm using UBI10 standard packages
RUN yum install -y nodejs && \
    yum clean all

# Install the stable GitHub Copilot CLI globally
RUN npm install -g @github/copilot

# Verify installation
RUN copilot --version

# Set default command to show help when container runs without arguments
CMD ["copilot", "--help"]