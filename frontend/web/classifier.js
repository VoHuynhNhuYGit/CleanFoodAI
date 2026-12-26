// Bundled MediaPipe runtime. Only model files are fetched. Pixels remain in the tab.
let classifier;
async function loadClassifier() {
  const {FilesetResolver,ImageClassifier}=await import('./vision/vision_bundle.js');
  const runtime=await FilesetResolver.forVisionTasks(new URL('vision/wasm',document.baseURI).href);
  return ImageClassifier.createFromOptions(runtime,{
    baseOptions:{modelAssetPath:new URL('b0_web.tflite',document.baseURI).href},
    maxResults:103,runningMode:'IMAGE'
  });
}
window.cleanfoodClassify=async bytes=>{
  classifier ??= loadClassifier();
  let engine;
  try {engine=await classifier;} catch(e){classifier=null; throw e;}
  const pixels=await createImageBitmap(new Blob([bytes],{type:'image/jpeg'}));
  try{
    const canvas=document.createElement('canvas'); canvas.width=canvas.height=224;
    const size=Math.min(pixels.width,pixels.height);
    canvas.getContext('2d').drawImage(pixels,Math.floor((pixels.width-size)/2),Math.floor((pixels.height-size)/2),size,size,0,0,224,224);
    const scores=new Array(103).fill(0);
    for(const category of engine.classify(canvas).classifications[0].categories){
      if(category.index<0||category.index>=scores.length)throw Error('labels');
      scores[category.index]=category.score;
    }
    return JSON.stringify(scores);
  } finally { pixels.close(); }
};
