import { defineConfig, devices } from '@playwright/test'

const backendPort = 8080
const webPort = 4173

export default defineConfig({
  testDir: './tests/e2e',
  fullyParallel: false,
  retries: 0,
  reporter: 'list',
  use: {
    baseURL: `http://127.0.0.1:${webPort}`,
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
  },
  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'] },
    },
  ],
  webServer: [
    {
      command: '.\\mvnw.cmd spring-boot:run',
      port: backendPort,
      reuseExistingServer: true,
      timeout: 120_000,
      cwd: '../backend',
    },
    {
      command: 'npm run build && npm run preview -- --host 127.0.0.1 --port 4173',
      port: webPort,
      reuseExistingServer: true,
      timeout: 120_000,
    },
  ],
})
