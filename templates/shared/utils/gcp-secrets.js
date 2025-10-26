/**
 * GCP Secret Manager Helper - Cluster Coding Framework
 * ALL API keys and secrets MUST be retrieved from GCP Secret Manager
 *
 * SECURITY RULE: No hardcoded secrets anywhere in codebase
 *
 * Usage:
 *   const { getSecret, loadAllSecrets } = require('./shared/utils/gcp-secrets');
 *
 *   // Get single secret
 *   const apiKey = await getSecret('openai-api-key');
 *
 *   // Load all secrets (call at app startup)
 *   await loadAllSecrets();
 */

const { SecretManagerServiceClient } = require('@google-cloud/secret-manager');

class GCPSecretManager {
    constructor() {
        this.client = new SecretManagerServiceClient();
        this.project = process.env.GOOGLE_CLOUD_PROJECT || 'your-gcp-project-id';
        this.cache = new Map();
    }

    /**
     * Get secret from GCP Secret Manager
     * @param {string} secretName - Name of the secret (e.g., 'openai-api-key')
     * @param {boolean} useCache - Whether to use cached value (default: true)
     * @returns {Promise<string>} Secret value
     */
    async getSecret(secretName, useCache = true) {
        // Check cache first
        if (useCache && this.cache.has(secretName)) {
            return this.cache.get(secretName);
        }

        try {
            const name = `projects/${this.project}/secrets/${secretName}/versions/latest`;
            const [version] = await this.client.accessSecretVersion({ name });
            const secret = version.payload.data.toString('utf8');

            // Cache the secret
            this.cache.set(secretName, secret);

            return secret;
        } catch (error) {
            console.error(`Failed to retrieve secret ${secretName}:`, error.message);
            throw new Error(`Secret ${secretName} not found in GCP Secret Manager`);
        }
    }

    /**
     * Load all secrets from environment variables that reference GCP
     * Converts process.env.VAR_NAME = 'gcp-secret:secret-name' to actual values
     *
     * IMPORTANT: Call this at application startup before using any secrets
     */
    async loadAllSecrets() {
        const secretPromises = [];

        for (const [key, value] of Object.entries(process.env)) {
            if (typeof value === 'string' && value.startsWith('gcp-secret:')) {
                const secretName = value.replace('gcp-secret:', '');
                secretPromises.push(
                    this.getSecret(secretName).then(secret => {
                        process.env[key] = secret;
                        return { key, loaded: true };
                    }).catch(error => {
                        console.warn(`Warning: Could not load ${key} from GCP Secret Manager`);
                        return { key, loaded: false, error: error.message };
                    })
                );
            }
        }

        const results = await Promise.all(secretPromises);
        const successCount = results.filter(r => r.loaded).length;
        console.log(`✓ Loaded ${successCount}/${results.length} secrets from GCP Secret Manager`);

        // Log failures (but don't expose secret names in production)
        const failures = results.filter(r => !r.loaded);
        if (failures.length > 0 && process.env.NODE_ENV !== 'production') {
            console.warn(`Failed to load: ${failures.map(f => f.key).join(', ')}`);
        }

        return results;
    }

    /**
     * Clear cached secrets (useful for testing or security)
     */
    clearCache() {
        this.cache.clear();
    }

    /**
     * List all secrets in the project (requires list permission)
     * Useful for debugging secret configuration
     */
    async listSecrets() {
        try {
            const [secrets] = await this.client.listSecrets({
                parent: `projects/${this.project}`,
            });
            return secrets.map(s => s.name.split('/').pop());
        } catch (error) {
            console.error('Failed to list secrets:', error.message);
            return [];
        }
    }
}

// Singleton instance
const secretManager = new GCPSecretManager();

module.exports = {
    GCPSecretManager,
    secretManager,
    getSecret: (name) => secretManager.getSecret(name),
    loadAllSecrets: () => secretManager.loadAllSecrets(),
    listSecrets: () => secretManager.listSecrets()
};
