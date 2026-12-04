const slider = document.querySelector('#factor');
const demo = document.querySelector('#demo');
const image = demo.querySelector('.corrected');
const factorOutput = document.querySelector('#selected-factor');
const aspectOutput = document.querySelector('#aspect');
const presets = [...demo.querySelectorAll('button[data-factor]')];

function updatePreview() {
  const factor = slider.valueAsNumber;
  const visibleFactor = factor.toFixed(2);
  // Limit the transformed frame within its panel while preserving its ratio.
  const scale = factor / 1.5;
  image.style.transform = `scale(${Math.min(scale, 1)}, ${Math.min(1, 1 / scale)})`;
  factorOutput.value = `${visibleFactor}×`;
  aspectOutput.value = `${(1.6 * factor).toFixed(2)}:1`;
  slider.setAttribute('aria-valuetext', `${visibleFactor} times`);
  for (const preset of presets) {
    preset.setAttribute('aria-pressed', Number(preset.dataset.factor) === factor);
  }
}

slider.addEventListener('input', updatePreview);
for (const preset of presets) {
  preset.addEventListener('click', () => {
    slider.value = preset.dataset.factor;
    updatePreview();
  });
}
updatePreview();
