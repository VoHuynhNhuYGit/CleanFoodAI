// Use a local Flutter Web build compiled with FIREBASE_EMULATOR=true.
const {chromium} = require('playwright-core');
const {randomUUID} = require('node:crypto');
const assert = require('node:assert/strict');
const url = process.env.APP_URL || 'http://127.0.0.1:8712/';
assert.ok(['localhost','127.0.0.1'].includes(new URL(url).hostname));

(async () => {
  const browser = await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
  const errors = [];
  const password = randomUUID();
  const accountA = randomUUID()+'@example.test';
  const accountB = randomUUID()+'@example.test';
  let page;
  const snapshot = () => page.locator('body').ariaSnapshot();
  const button = name => page.getByRole('button',{name,exact:true}).last();
  const click = async name => {
    await button(name).click({force:true});
    await page.waitForTimeout(700);
  };
  const fill = async (index, text) => {
    const field = page.getByRole('textbox').nth(index);
    await field.click({force:true});
    await page.waitForTimeout(220);
    await page.keyboard.press('Control+a');
    await page.keyboard.type(text,{delay:25});
    await page.waitForTimeout(180);
  };
  async function open() {
    page = await browser.newPage({viewport:{width:1440,height:1050}});
    page.setDefaultTimeout(10000);
    page.on('pageerror', e=>errors.push(e.message));
    await page.goto(url+'#/profile');
    await enable();
  }
  async function enable() {
    await page.waitForFunction(()=>document.querySelector('flt-semantics-placeholder'));
    await page.evaluate(()=>document.querySelector('flt-semantics-placeholder').click());
    await page.waitForTimeout(1500);
    assert.match(await snapshot(),/Môi trường thử nghiệm Firebase Emulator/);
  }
  async function login(email, create) {
    await click('Đăng nhập hoặc đăng ký');
    if (create) await click('Tạo tài khoản mới');
    await fill(0,email);
    await fill(1,password);
    if (create) await fill(2,password);
    await click(create ? 'Đăng ký' : 'Đăng nhập');
    await button('Đăng xuất').waitFor();
    assert.ok((await snapshot()).includes(email));
  }
  async function logout() {
    await click('Đăng xuất');
    await click('Đăng xuất');
    await button('Đăng nhập hoặc đăng ký').waitFor();
  }
  async function sync() {
    await page.locator('[role="switch"],[role="checkbox"]').filter({hasText:/Đồng bộ dữ liệu/})
      .or(page.getByRole('switch',{name:/Đồng bộ dữ liệu/}))
      .or(page.getByRole('checkbox',{name:/Đồng bộ dữ liệu/})).first().click({force:true});
    await click('Bật');
    for (let i=0;i<50;i++) {
      if ((await snapshot()).includes('Đã đồng bộ')) return;
      await page.waitForTimeout(500);
    }
    throw new Error('Sync did not finish');
  }
  try {
    await open();
    await login(accountA,true);
    await click('Thư viện món ăn');
    await click('Tạo món');
    for (const [i,s] of ['Bun A','77','5','8','3'].entries()) await fill(i,s);
    await click('Lưu món');
    await page.getByRole('checkbox',{name:'200 g',exact:true}).click({force:true});
    await page.waitForTimeout(650);
    await click('Lưu bữa ăn');
    assert.match(await snapshot(),/154 kcal/);
    await click('Thực đơn');
    assert.match(await snapshot(),/Bun A/);
    await click('Lưu thực đơn');
    await fill(-1,'Menu A');
    await click('Lưu thực đơn');
    assert.match(await snapshot(),/Menu A/);
    await click('Lên kế hoạch');
    await click('OK');
    await click('Lưu kế hoạch');
    assert.match(await snapshot(),/Menu A/);
    await click('Cá nhân');
    await logout();
    await login(accountB,true);
    await click('Thực đơn');
    assert.doesNotMatch(await snapshot(),/Bun A|Menu A/);
    await click('Thư viện món ăn');
    assert.match(await snapshot(),/Thư viện còn trống/);
    await click('Cá nhân');
    await logout();
    await login(accountA,false);
    await page.reload();
    await enable();
    assert.ok((await snapshot()).includes(accountA));
    await click('Thực đơn');
    assert.match(await snapshot(),/Bun A/);
    await page.getByRole('checkbox',{name:'Đã lưu'}).click({force:true});
    await page.waitForTimeout(650);
    assert.match(await snapshot(),/Menu A/);
    console.log('PASS two accounts, separate foods, journal, saved menu, plan and session reload');
    await click('Cá nhân');
    await sync();
    await open();
    await login(accountA,false);
    await sync();
    await click('Thực đơn');
    assert.match(await snapshot(),/Bun A/);
    for (const name of ['Đã lưu','Kế hoạch']) {
      await page.getByRole('checkbox',{name,exact:true}).click({force:true});
      await page.waitForTimeout(650);
      assert.match(await snapshot(),/Menu A/);
    }
    assert.deepEqual(errors,[]);
    console.log('PASS account A restored on a fresh browser after explicit sync');
  } catch(e) {
    console.error((await snapshot()).replaceAll(password,'***').slice(-1900),errors);
    throw e;
  } finally {
    await browser.close();
  }
})().catch(e=>{console.error(e.message);process.exitCode=1;});
