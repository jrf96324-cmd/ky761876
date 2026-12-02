// 用法：python3 gen_model.py && python3 gen_preview.py && node shot.cjs && python3 gen_excel.py
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1024,height:768},deviceScaleFactor:1});
for(const m of ['sim','ids','bg']){await p.goto('file://'+__dirname+'/preview_'+m+'.html');await p.screenshot({path:__dirname+'/W10_'+m+'.png'});}
await b.close();})();
