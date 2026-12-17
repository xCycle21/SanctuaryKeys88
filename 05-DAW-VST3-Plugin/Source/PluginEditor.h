#pragma once

#include "PluginProcessor.h"

class SanctuaryLookAndFeel final : public juce::LookAndFeel_V4
{
public:
    SanctuaryLookAndFeel();
    void drawRotarySlider (juce::Graphics&, int x, int y, int width, int height,
                           float sliderPosProportional, float rotaryStartAngle,
                           float rotaryEndAngle, juce::Slider&) override;
};

class SanctuaryKeys88FXAudioProcessorEditor final : public juce::AudioProcessorEditor,
                                                    private juce::Timer
{
public:
    explicit SanctuaryKeys88FXAudioProcessorEditor (SanctuaryKeys88FXAudioProcessor&);
    ~SanctuaryKeys88FXAudioProcessorEditor() override;

    void paint (juce::Graphics&) override;
    void resized() override;

private:
    void timerCallback() override;

    struct RotaryControl
    {
        juce::Slider slider;
        juce::Label label;
        std::unique_ptr<juce::AudioProcessorValueTreeState::SliderAttachment> attachment;
    };

    void initRotary (RotaryControl& rc, const juce::String& paramId, const juce::String& title, const juce::String& suffix);

    SanctuaryKeys88FXAudioProcessor& audioProcessor;
    SanctuaryLookAndFeel lnf;

    juce::ComboBox presetBox;
    juce::Label bpmStatusLabel;

    RotaryControl rcSwell, rcDrive, rcEqLow, rcEqMid, rcEqHigh;
    RotaryControl rcChorusMix, rcDelayMix, rcDelayFb, rcManualBpm;
    RotaryControl rcReverbMix, rcReverbSize, rcReverbDamp, rcMasterVol;

    juce::ToggleButton btnChorusOn { "Chorus ON" };
    juce::ToggleButton btnDelayOn { "Delay ON" };
    juce::ToggleButton btnSyncBpm { "Sync DAW BPM" };
    juce::ToggleButton btnReverbOn { "Reverb ON" };
    juce::ToggleButton btnWetOnly { "100% Wet Aux" };
    juce::ComboBox subdivBox;

    std::unique_ptr<juce::AudioProcessorValueTreeState::ButtonAttachment> attChorusOn, attDelayOn, attSyncBpm, attReverbOn, attWetOnly;
    std::unique_ptr<juce::AudioProcessorValueTreeState::ComboBoxAttachment> attSubdiv;

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR (SanctuaryKeys88FXAudioProcessorEditor)
};
