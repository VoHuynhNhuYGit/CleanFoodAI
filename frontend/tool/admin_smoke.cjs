// Run against admin-demo.cmd with the local, generated DEMO_PASSWORD.
const { chromium } = require('playwright-core');
const assert = require('node:assert/strict');

(async () => {
  assert.ok(process.env.DEMO_PASSWORD);
  const browser = await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
  const page = await browser.newPage({viewport:{width:1440,height:1000}});
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  const button = name => page.getByRole('button', {name,exact:true}).first();
  try {
    await page.goto('http://127.0.0.1:5000/admin');
    await page.waitForFunction(() => document.querySelector('flt-semantics-placeholder'));
    await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click());
    await button('Đăng nhập').waitFor({timeout:20000});
    await page.waitForTimeout(500);
    for (const [i,value] of ['admin@example.test',process.env.DEMO_PASSWORD].entries()) {
      const input = page.getByRole('textbox').nth(i);
      await input.click({force:true});
      await page.waitForTimeout(250);
      await page.keyboard.type(value,{delay:35});
      await page.waitForTimeout(250);
    }
    await button('Đăng nhập').click({force:true});
    await button('Món ăn').waitFor({timeout:25000});
    await page.getByRole('group',{name:/admin@example\.test/}).first().waitFor({timeout:15000});
    await page.waitForTimeout(500);
    await page.screenshot({path:'build/admin-dashboard.png'});
    await button('Món ăn').click({force:true});
    await button('Thêm món').waitFor({timeout:15000});
    await button('Phản hồi AI').click({force:true});
    await page.waitForTimeout(1200);
    assert.match(await page.locator('body').ariaSnapshot(),/Chưa có phản hồi AI/);
    assert.deepEqual(errors,[]);
    console.log('Admin web pass: sign in, users, catalog, AI reports');
  } catch (error) {
    console.error(errors, (await page.locator('body').ariaSnapshot()).replaceAll(process.env.DEMO_PASSWORD, '***').slice(0,1700));
    await page.screenshot({path:'build/admin-failure.png'});
    throw error;
  } finally {
    await browser.close();
  }
})().catch(e=>{console.error(e.message);process.exitCode=1;});
