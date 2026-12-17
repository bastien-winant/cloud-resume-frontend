import { test, expect } from '@playwright/test';

test.describe('homepage', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/');
  });

  test('shows the page identity and main sections', async ({ page }) => {
    await expect(page).toHaveTitle('Bastien Winant');
    await expect(page.getByRole('heading', { level: 1 })).toHaveText('Bastien Winant');
    await expect(page.getByAltText('Portrait of Bastien Winant')).toBeVisible();

    for (const section of ['about', 'side projects', 'certificates', 'contact']) {
      await expect(page.getByRole('heading', { name: section, exact: true })).toBeVisible();
    }
  });

  test('shows the introductory copy and resume entries', async ({ page }) => {
    await expect(
      page.getByText(/I’m a passionate UX designer striving to create intuitive and engaging experiences/)
    ).toBeVisible();
    await expect(page.getByText('AWS AI Practitioner')).toBeVisible();
    await expect(page.getByText('AWS Data Engineer - Associate')).toBeVisible();
    await expect(page.getByText('AWS Solutions Architect - Associate')).toBeVisible();
  });

  test('uses valid destinations for external links', async ({ page }) => {
    const links = page.getByRole('main').getByRole('link');

    await expect(links).toHaveCount(11);
    await expect(links.first()).toHaveAttribute('href', 'mailto:bastien.winant@gmail.com');
    await expect(links.first()).toHaveAttribute('target', '_blank');
    await expect(page.getByRole('link', { name: 'Bastien Winant' }).first()).toHaveAttribute(
      'href',
      'https://www.linkedin.com/in/bastienwinant/'
    );
  });
});
