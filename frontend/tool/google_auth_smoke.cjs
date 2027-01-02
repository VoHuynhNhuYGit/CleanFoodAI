// Run against a local FIREBASE_EMULATOR=true web build only.
const {chromium} = require('playwright-core');
const {randomUUID} = require('node:crypto');
const assert = require('node:assert/strict');
const url = new URL(process.env.APP_URL || 'http://127.0.0.1:8713/');
assert.ok(['localhost', '127.0.0.1'].includes(url.hostname));

(async () => {
  const browser = await chromium.launch({channel:'chrome', args:['--enable-unsafe-swiftshader']});
  const email = randomUUID() + '@example.test';
  try {
    const page = await browser.newPage({viewport:{width:390, height:850}});
    page.setDefaultTimeout(15000);
    const button = name => page.getByRole('button', {name, exact:true}).last();
    const waitForText = async text => {
      for (let i = 0; i < 60; i++) {
        if ((await page.locator('body').ariaSnapshot()).includes(text)) return;
        await page.waitForTimeout(250);
      }
      throw new Error('Missing UI text: ' + text + '\n' + await page.locator('body').ariaSnapshot());
    };
    const click = async name => {
      await button(name).click({force:true});
      await page.waitForTimeout(500);
    };
    const enable = async () => {
      await page.locator('flt-semantics-placeholder').evaluate(el => el.click());
      await waitForText('Môi trường thử nghiệm Firebase Emulator');
    };
    const popup = async () => {
      const [picker] = await Promise.all([
        page.waitForEvent('popup'), click('Tiếp tục với Google'),
      ]);
      await picker.waitForLoadState('domcontentloaded');
      assert.equal(new URL(picker.url()).origin, 'http://127.0.0.1:9099');
      assert.equal(new URL(picker.url()).searchParams.get('providerId'), 'google.com');
      return picker;
    };
    await page.goto(new URL('#/profile', url).href);
    await enable();
    await click('Đăng nhập hoặc đăng ký');
    await click('Quên mật khẩu?');
    assert.equal(await button('Tiếp tục với Google').count(), 0);
    await click('Quay lại đăng nhập');
    await (await popup()).close();
    await waitForText('Đã hủy xác thực Google.');
    const picker = await popup();
    await picker.locator('#add-account-button').click();
    await picker.locator('#email-input').fill(email);
    await picker.locator('#sign-in').click();
    await button('Đăng xuất').waitFor();
    await page.reload();
    await enable();
    await button('Đăng xuất').waitFor();
    assert.ok((await page.locator('body').ariaSnapshot()).includes(email));
    await click('Xóa tài khoản');
    await waitForText('chọn lại đúng tài khoản Google');
    assert.equal(await page.getByRole('textbox').count(), 0);
    await click('Đóng');
    await click('Đăng xuất');
    await click('Đăng xuất');
    await button('Đăng nhập hoặc đăng ký').waitFor();
    await page.goto(new URL('#/admin', url).href);
    await waitForText('Đăng nhập quản trị');
    await page.waitForTimeout(500);
    const adminPicker = await popup();
    await adminPicker.locator('.js-reuse-account').filter({hasText:email}).click();
    await waitForText('Cần quyền quản trị');
    console.log('Google emulator: cancel, retry, session, reauthentication UI, logout and admin access checks passed.');
  } finally {
    await browser.close();
  }
})().catch(e => { console.error(e); process.exitCode = 1; });
