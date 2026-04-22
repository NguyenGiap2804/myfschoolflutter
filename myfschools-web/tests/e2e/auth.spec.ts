import { expect, test } from '@playwright/test'

async function signIn(page: import('@playwright/test').Page, username: string, password = '123456') {
  await page.goto('/login')
  await page.getByTestId('login-username').fill(username)
  await page.getByTestId('login-password').fill(password)
  await page.getByTestId('login-submit').click()
}

test.describe('web auth routing', () => {
  test('admin01 goes directly to admin dashboard', async ({ page }) => {
    await signIn(page, 'admin01')
    await expect(page).toHaveURL(/\/admin\/dashboard$/)
  })

  test('student01 goes directly to student dashboard', async ({ page }) => {
    await signIn(page, 'student01')
    await expect(page).toHaveURL(/\/student\/dashboard$/)
  })

  test('adminstudent01 sees role picker and can choose student', async ({ page }) => {
    await signIn(page, 'adminstudent01')
    await expect(page).toHaveURL(/\/role-select$/)
    await page.getByTestId('role-option-student').click()
    await expect(page).toHaveURL(/\/student\/dashboard$/)

    await page.goto('/')
    await expect(page).toHaveURL(/\/student\/dashboard$/)
  })

  test('hybrid01 goes directly to student dashboard on web', async ({ page }) => {
    await signIn(page, 'hybrid01')
    await expect(page).toHaveURL(/\/student\/dashboard$/)
  })

  test('parent01 is rejected from web portal', async ({ page }) => {
    await signIn(page, 'parent01')
    await expect(page).toHaveURL(/\/login$/)
    await expect(page.getByTestId('login-error')).toBeVisible()
  })
})
