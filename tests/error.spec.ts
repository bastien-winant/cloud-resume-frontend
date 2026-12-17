import { test, expect } from '@playwright/test';

test.describe('error page', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/error');
  });

  test('shows the error page and a link back to home', async ({ page }) => {
    await expect(page).toHaveURL(/\/error$/);
    await expect(page).toHaveTitle('Bastien Winant');

    const homeLink = page.getByRole('link', { name: 'Back to home page' });
    await expect(homeLink).toBeVisible();
    await expect(homeLink).toHaveAttribute('href', '/');
    await expect(homeLink).toHaveAttribute('target', '_self');
  });

  test('returns to the homepage from the back link', async ({ page }) => {
    await page.getByRole('link', { name: 'Back to home page' }).click();

    await expect(page).toHaveURL('/');
    await expect(page).toHaveTitle('Bastien Winant');
    await expect(page.getByRole('heading', { level: 1 })).toHaveText('Bastien Winant');
  });
});
