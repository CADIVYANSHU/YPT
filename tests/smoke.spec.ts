import { test, expect } from '@playwright/test';

test('main app renders the sign-in entry point without credentials', async ({ page }) => {
 await page.goto('/');
 await expect(page.getByRole('heading', { name: /make your study time count/i })).toBeVisible();
 await expect(page.getByPlaceholder('Email address')).toBeVisible();
});

test('pastel study workspace route renders its protected entry point', async ({ page }) => {
 await page.goto('/studio');
 await expect(page.getByRole('heading', { name: /your study space, in one place/i })).toBeVisible();
 await expect(page.getByRole('link', { name: /go to sign in/i })).toBeVisible();
});

test('CA academy route is reachable', async ({ page }) => {
 await page.goto('/academy');
 await expect(page.locator('body')).toContainText(/sign in|syllabus|academy/i);
});
