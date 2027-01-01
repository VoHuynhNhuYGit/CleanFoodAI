// Keep all model and pixel data local. Dart supplies center-cropped RGB bytes.
let classifier;
window.cleanfoodClassify = async (model, rgb) => {
  if (!classifier) {
    tfweb.tflite_web_api.setWasmPath(new URL('tflite/', document.baseURI).href);
    classifier = tfweb.TFLiteWebModelRunner.create(
      model.slice().buffer, {numThreads: 1}
    );
  }
  try {
    const runner = await classifier;
    const [input] = runner.getInputs();
    const pixels = input.data();
    if (input.shape !== '1,224,224,3' || !(pixels instanceof Float32Array)
        || pixels.length !== rgb.length) throw Error('Input tensor');
    pixels.set(rgb);
    if (!runner.infer()) throw Error('Inference failed');
    const [output] = runner.getOutputs();
    const scores = output.data();
    if (output.shape !== '1,103' || !(scores instanceof Float32Array))
      throw Error('Output tensor');
    return JSON.stringify(Array.from(scores));
  } catch (error) {
    classifier = null;
    throw error;
  }
};
