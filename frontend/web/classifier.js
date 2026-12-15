// Bundled MediaPipe runtime. Only model files are fetched. Pixels remain in the tab.
let classifier;
async function loadClassifier() {
  const {FilesetResolver,ImageClassifier}=await import('./vision/vision_bundle.js');
  const runtime=await FilesetResolver.forVisionTasks(new URL('vision/wasm',document.baseURI).href);
  return ImageClassifier.createFromOptions(runtime,{
    baseOptions:{modelAssetPath:new URL('assets/assets/models/food_model.tflite',document.baseURI).href},
    maxResults:4,runningMode:'IMAGE'
  });
}
window.cleanfoodClassify=async bytes=>{
  classifier ??= loadClassifier();
  let engine;
  try {engine=await classifier;} catch(e){classifier=null; throw e;}
  const pixels=await createImageBitmap(new Blob([bytes],{type:'image/jpeg'}));
  try{
    const scores=new Array(2024).fill(0);
    for(const category of engine.classify(pixels).classifications[0].categories){
      if(category.index<0||category.index>=scores.length)throw Error('labels');
      scores[category.index]=category.score;
    }
    return JSON.stringify(scores);
  } finally { pixels.close(); }
};
