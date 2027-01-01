// Use an isolated Playwright context with a local web build and a synthetic image.
const { chromium } = require("playwright-core");
const assert = require("node:assert/strict");
const url = process.env.APP_URL || "http://127.0.0.1:8712/";
if (!["localhost","127.0.0.1"].includes(new URL(url).hostname)) throw Error("Local test only");
(async () => {
  const browser = await chromium.launch({ channel: "chrome", args:["--enable-unsafe-swiftshader"] });
  try {
    const page = await browser.newPage({ viewport: { width:1440, height:1000 } });
    const errors=[];
    page.on("pageerror", err=>errors.push(String(err)));
    const enable = async () => {
      await page.waitForFunction(()=>!!document.querySelector("flt-semantics-placeholder"));
      await page.evaluate(()=>document.querySelector("flt-semantics-placeholder").click());
    };
    const button=(name)=>page.getByRole("button",{name,exact:true}).first();
    const click=async name=>{
      await button(name).click({timeout:15000,force:true});
      await page.waitForTimeout(850);
    };
    const snapshot=()=>page.locator("body").ariaSnapshot();
    await page.goto(url);
    await enable();
    await button("Quét món ăn").waitFor();
    const image=await page.screenshot();
    await click("Quét món ăn");
    const chooser = page.waitForEvent("filechooser");
    await click("Chọn ảnh có sẵn");
    await (await chooser).setFiles({ name:"sample.png",mimeType:"image/png",buffer:image });
    await click("Phân tích ảnh");
    await page.waitForFunction(()=>document.body.innerText.includes("Kết quả nhận diện"),null,{timeout:12000}).catch(()=>{});
    assert.match(await snapshot(),/Kết quả nhận diện/);
    await click("Tìm món thủ công");
    assert.match(await snapshot(), /Thư viện còn trống/);
    await click("Tạo món");
    for (const [name, value] of [
      ["Tên món", "Phở thịt"], ["Năng lượng", "77"], ["Protein", "5"],
      ["Carbohydrate", "8"], ["Chất béo", "3"],
    ]) {
      const field = page.getByRole("textbox", {name: new RegExp(name)});
      await field.click({force:true, timeout:5000});
      await page.keyboard.type(value, {delay:50});
    }
    await click("Lưu món");
    await page.getByRole("checkbox",{name:"200 g",exact:true}).click({force:true});
    await page.waitForTimeout(800);
    assert.match(await snapshot(),/154 kcal/);
    await button("Lưu bữa ăn").click();
    await page.waitForTimeout(1200);
    assert.match(await snapshot(),/200 g · 154 kcal/);
    await click("Thống kê");
    assert.match(await snapshot(),/154 kcal/);
    await click("Trang chủ");
    await page.reload();
    await enable();
    await button("Quét món ăn").waitFor();
    await page.waitForTimeout(1000);
    assert.match(await snapshot(),/154 kcal/);
    assert.deepEqual(errors,[]);
    console.log("Web pass: local recognition, correction, 200 g, 154 kcal, diary, analytics, reload");
  } finally { await browser.close(); }
})().catch(e=>{ console.error(e);process.exitCode=1; });
