#include "PluginEditor.h"

namespace
{
    const juce::Colour kBgObsidian  { 0xff07080c };
    const juce::Colour kBgPanel     { 0xff101420 };
    const juce::Colour kGoldPrimary { 0xffd4af37 };
    const juce::Colour kGoldBright  { 0xfff5d77f };
    const juce::Colour kIvory       { 0xfff7f4ed };
    const juce::Colour kStone       { 0xff94a3b8 };
}

SanctuaryLookAndFeel::SanctuaryLookAndFeel()
{
    setColour (juce::ResizableWindow::backgroundColourId, kBgObsidian);
    setColour (juce::Slider::textBoxTextColourId, kGoldBright);
    setColour (juce::Slider::textBoxOutlineColourId, juce::Colours::transparentBlack);
    setColour (juce::Label::textColourId, kIvory);
    setColour (juce::ComboBox::backgroundColourId, kBgPanel);
    setColour (juce::ComboBox::textColourId, kIvory);
    setColour (juce::ComboBox::outlineColourId, kGoldPrimary.withAlpha (0.45f));
    setColour (juce::ToggleButton::textColourId, kIvory);
    setColour (juce::ToggleButton::tickColourId, kGoldBright);
}

void SanctuaryLookAndFeel::drawRotarySlider (juce::Graphics& g, int x, int y, int width, int height,
                                             float sliderPos, float rotaryStartAngle,
                                             float rotaryEndAngle, juce::Slider&)
{
    const float radius = static_cast<float> (juce::jmin (width / 2, height / 2)) - 5.0f;
    const float cx = static_cast<float> (x) + static_cast<float> (width) * 0.5f;
    const float cy = static_cast<float> (y) + static_cast<float> (height) * 0.5f;
    const float angle = rotaryStartAngle + sliderPos * (rotaryEndAngle - rotaryStartAngle);

    g.setColour (juce::Colour (0xff1a2030));
    g.fillEllipse (cx - radius, cy - radius, radius * 2.0f, radius * 2.0f);

    juce::Path trackArc;
    trackArc.addCentredArc (cx, cy, radius, radius, 0.0f, rotaryStartAngle, rotaryEndAngle, true);
    g.setColour (juce::Colours::white.withAlpha (0.12f));
    g.strokePath (trackArc, juce::PathStrokeType (3.0f, juce::PathStrokeType::curved, juce::PathStrokeType::rounded));

    juce::Path valueArc;
    valueArc.addCentredArc (cx, cy, radius, radius, 0.0f, rotaryStartAngle, angle, true);
    g.setColour (kGoldBright);
    g.strokePath (valueArc, juce::PathStrokeType (3.2f, juce::PathStrokeType::curved, juce::PathStrokeType::rounded));

    juce::Path pointer;
    pointer.addRoundedRectangle (-1.6f, -radius + 4.0f, 3.2f, radius * 0.45f, 1.5f);
    pointer.applyTransform (juce::AffineTransform::rotation (angle).translated (cx, cy));
    g.setColour (kGoldPrimary);
    g.fillPath (pointer);
}

SanctuaryKeys88FXAudioProcessorEditor::SanctuaryKeys88FXAudioProcessorEditor (SanctuaryKeys88FXAudioProcessor& p)
    : AudioProcessorEditor (&p), audioProcessor (p)
{
    setLookAndFeel (&lnf);
    setSize (860, 500);

    presetBox.addItemList ({ "Arena Cathedral", "Intimate Felt Altar", "Shimmer Dotted-8th", "Warm Tape Chorus", "Clean Studio Console" }, 1);
    presetBox.setSelectedId (1, juce::dontSendNotification);
    presetBox.onChange = [this] { audioProcessor.applyWorshipPreset (presetBox.getSelectedItemIndex()); };
    addAndMakeVisible (presetBox);

    bpmStatusLabel.setJustificationType (juce::Justification::centredRight);
    bpmStatusLabel.setColour (juce::Label::textColourId, kGoldBright);
    bpmStatusLabel.setText ("DAW Tempo: 76.0 BPM · 0-Sample Latency", juce::dontSendNotification);
    addAndMakeVisible (bpmStatusLabel);

    initRotary (rcSwell,      "swellPct",   "Swell (CC1/11)", "%");
    initRotary (rcDrive,      "drivePct",   "Tube Warmth",    "%");
    initRotary (rcEqLow,      "eqLowDb",    "EQ Low",         " dB");
    initRotary (rcEqMid,      "eqMidDb",    "EQ Mid",         " dB");
    initRotary (rcEqHigh,     "eqHighDb",   "EQ High",        " dB");

    initRotary (rcChorusMix,  "chorusMix",  "Chorus Mix",     "%");
    initRotary (rcDelayMix,   "delayMix",   "Delay Mix",      "%");
    initRotary (rcDelayFb,    "delayFb",    "Feedback",       "%");
    initRotary (rcManualBpm,  "manualBpm",  "Manual BPM",     "");

    initRotary (rcReverbMix,  "reverbMix",  "Cathedral Mix",  "%");
    initRotary (rcReverbSize, "reverbSize", "Room Size",      "%");
    initRotary (rcReverbDamp, "reverbDamp", "Damping",        "%");
    initRotary (rcMasterVol,  "masterVol",  "Master Out",     "%");

    subdivBox.addItemList ({ "1/4 Note", "Dotted 1/8", "1/8 Note", "1/16 Note" }, 1);
    addAndMakeVisible (subdivBox);
    attSubdiv = std::make_unique<juce::AudioProcessorValueTreeState::ComboBoxAttachment> (audioProcessor.apvts, "delaySubdiv", subdivBox);

    auto setupToggle = [this] (juce::ToggleButton& b, const char* id, std::unique_ptr<juce::AudioProcessorValueTreeState::ButtonAttachment>& att)
    {
        addAndMakeVisible (b);
        att = std::make_unique<juce::AudioProcessorValueTreeState::ButtonAttachment> (audioProcessor.apvts, id, b);
    };

    setupToggle (btnChorusOn, "chorusOn",    attChorusOn);
    setupToggle (btnDelayOn,  "delayOn",     attDelayOn);
    setupToggle (btnSyncBpm,  "syncHostBpm", attSyncBpm);
    setupToggle (btnReverbOn, "reverbOn",    attReverbOn);
    setupToggle (btnWetOnly,  "wetOnly",     attWetOnly);

    startTimerHz (10);
}

SanctuaryKeys88FXAudioProcessorEditor::~SanctuaryKeys88FXAudioProcessorEditor()
{
    stopTimer();
    setLookAndFeel (nullptr);
}

void SanctuaryKeys88FXAudioProcessorEditor::initRotary (RotaryControl& rc, const juce::String& paramId,
                                                        const juce::String& title, const juce::String& suffix)
{
    rc.slider.setSliderStyle (juce::Slider::RotaryHorizontalVerticalDrag);
    rc.slider.setTextBoxStyle (juce::Slider::TextBoxBelow, false, 68, 18);
    rc.slider.setTextValueSuffix (suffix);
    addAndMakeVisible (rc.slider);

    rc.label.setText (title, juce::dontSendNotification);
    rc.label.setJustificationType (juce::Justification::centred);
    rc.label.setColour (juce::Label::textColourId, kStone);
    rc.label.setFont (juce::FontOptions (12.0f, juce::Font::bold));
    addAndMakeVisible (rc.label);

    rc.attachment = std::make_unique<juce::AudioProcessorValueTreeState::SliderAttachment> (
        audioProcessor.apvts, paramId, rc.slider);
}

void SanctuaryKeys88FXAudioProcessorEditor::timerCallback()
{
    const double bpm = audioProcessor.getLastHostBpm();
    bpmStatusLabel.setText ("DAW Tempo: " + juce::String (bpm, 1) + " BPM · 0-Sample DSP Latency", juce::dontSendNotification);
}

void SanctuaryKeys88FXAudioProcessorEditor::paint (juce::Graphics& g)
{
    g.fillAll (kBgObsidian);

    // Header Bar
    g.setColour (kBgPanel);
    g.fillRoundedRectangle (12.0f, 10.0f, static_cast<float> (getWidth() - 24), 52.0f, 12.0f);
    g.setColour (kGoldPrimary.withAlpha (0.4f));
    g.drawRoundedRectangle (12.0f, 10.0f, static_cast<float> (getWidth() - 24), 52.0f, 12.0f, 1.0f);

    g.setColour (kGoldBright);
    g.setFont (juce::FontOptions (21.0f, juce::Font::bold));
    g.drawText (juce::String ("SANCTUARY KEYS 88 FX  v") + JucePlugin_VersionString, 26, 16, 330, 24, juce::Justification::centredLeft);

    g.setColour (kStone);
    g.setFont (juce::FontOptions (11.5f));
    g.drawText ("Native VST3 Worship Rack · Waveform / ASIO Ready", 26, 39, 320, 16, juce::Justification::centredLeft);

    // Module Cards
    auto drawCard = [&] (juce::Rectangle<float> r, const juce::String& heading)
    {
        g.setColour (kBgPanel);
        g.fillRoundedRectangle (r, 14.0f);
        g.setColour (kGoldPrimary.withAlpha (0.28f));
        g.drawRoundedRectangle (r, 14.0f, 1.0f);
        g.setColour (kGoldBright);
        g.setFont (juce::FontOptions (13.0f, juce::Font::bold));
        g.drawText (heading, r.reduced (14.0f, 8.0f).removeFromTop (20.0f), juce::Justification::centredLeft);
    };

    drawCard ({ 12.0f,  74.0f, 836.0f, 188.0f }, "1. SWELL FILTER, TUBE WARMTH & 3-BAND WORSHIP CONSOLE EQ");
    drawCard ({ 12.0f, 274.0f, 412.0f, 212.0f }, "2. ANALOG CHORUS & BPM-SYNCED TAPE DELAY");
    drawCard ({ 436.0f, 274.0f, 412.0f, 212.0f }, "3. CATHEDRAL REVERB & MASTER OUTPUT");
}

void SanctuaryKeys88FXAudioProcessorEditor::resized()
{
    presetBox.setBounds (374, 22, 196, 28);
    bpmStatusLabel.setBounds (580, 22, 256, 28);

    auto placeRotary = [] (RotaryControl& rc, int x, int y, int w, int h)
    {
        rc.label.setBounds (x, y, w, 18);
        rc.slider.setBounds (x, y + 18, w, h - 18);
    };

    // Row 1: 5 Controls across Swell + Warmth + 3-Band EQ
    const int r1Y = 108, r1W = 152, r1H = 136;
    placeRotary (rcSwell,  28,  r1Y, r1W, r1H);
    placeRotary (rcDrive,  192, r1Y, r1W, r1H);
    placeRotary (rcEqLow,  356, r1Y, r1W, r1H);
    placeRotary (rcEqMid,  520, r1Y, r1W, r1H);
    placeRotary (rcEqHigh, 684, r1Y, r1W, r1H);

    // Row 2 Left: Chorus & Tape Delay
    btnChorusOn.setBounds (26,  304, 100, 24);
    btnDelayOn.setBounds  (132, 304, 96,  24);
    btnSyncBpm.setBounds  (230, 304, 118, 24);
    subdivBox.setBounds   (26,  450, 140, 24);

    const int r2Y = 332, r2W = 94, r2H = 112;
    placeRotary (rcChorusMix, 24,  r2Y, r2W, r2H);
    placeRotary (rcDelayMix,  122, r2Y, r2W, r2H);
    placeRotary (rcDelayFb,   220, r2Y, r2W, r2H);
    placeRotary (rcManualBpm, 318, r2Y, r2W, r2H);

    // Row 2 Right: Cathedral Reverb & Master
    btnReverbOn.setBounds (450, 304, 110, 24);
    btnWetOnly.setBounds  (570, 304, 130, 24);

    placeRotary (rcReverbMix,  448, r2Y, r2W, r2H);
    placeRotary (rcReverbSize, 546, r2Y, r2W, r2H);
    placeRotary (rcReverbDamp, 644, r2Y, r2W, r2H);
    placeRotary (rcMasterVol,  742, r2Y, r2W, r2H);
}
