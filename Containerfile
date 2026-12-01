FROM registry.access.redhat.com/ubi10/ubi:latest

# Install Node.js and npm using UBI10 standard packages
RUN yum install -y nodejs && \
    yum clean all

# Install the stable GitHub Copilot CLI globally
RUN npm install -g @github/copilot

# Default to an OpenAI-compatible local model endpoint. Override these at run
# time for your model server; never put a real API key in the image.
ENV COPILOT_PROVIDER_TYPE=openai \
    COPILOT_PROVIDER_BASE_URL=http://host.containers.internal:1234/v1 \
    COPILOT_PROVIDER_API_KEY="" \
    COPILOT_PROVIDER_MODEL_ID=local-model \
    COPILOT_PROVIDER_WIRE_MODEL=local-model \
    COPILOT_MODEL=local-model

# Verify installation
RUN copilot --version

# Set default command to show help when container runs without arguments
CMD ["copilot", "--help"]