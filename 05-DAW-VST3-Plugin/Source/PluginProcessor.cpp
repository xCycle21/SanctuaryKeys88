#include "PluginProcessor.h"
#include "PluginEditor.h"
#include <cmath>
#include <algorithm>

SanctuaryKeys88FXAudioProcessor::SanctuaryKeys88FXAudioProcessor()
    : AudioProcessor (BusesProperties()
                          .withInput  ("Input",  juce::AudioChannelSet::stereo(), true)
                          .withOutput ("Output", juce::AudioChannelSet::stereo(), true)),
      apvts (*this, nullptr, "SANCTUARY_FX_STATE", createParameterLayout())
{
    pSwellPct    = apvts.getRawParameterValue ("swellPct");
    pDrivePct    = apvts.getRawParameterValue ("drivePct");
    pEqLowDb     = apvts.getRawParameterValue ("eqLowDb");
    pEqMidDb     = apvts.getRawParameterValue ("eqMidDb");
    pEqHighDb    = apvts.getRawParameterValue ("eqHighDb");
    pChorusMix   = apvts.getRawParameterValue ("chorusMix");
    pChorusOn    = apvts.getRawParameterValue ("chorusOn");
    pDelayMix    = apvts.getRawParameterValue ("delayMix");
    pDelayFb     = apvts.getRawParameterValue ("delayFb");
    pDelaySubdiv = apvts.getRawParameterValue ("delaySubdiv");
    pDelayOn     = apvts.getRawParameterValue ("delayOn");
    pManualBpm   = apvts.getRawParameterValue ("manualBpm");
    pSyncHostBpm = apvts.getRawParameterValue ("syncHostBpm");
    pReverbMix   = apvts.getRawParameterValue ("reverbMix");
    pReverbSize  = apvts.getRawParameterValue ("reverbSize");
    pReverbDamp  = apvts.getRawParameterValue ("reverbDamp");
    pReverbOn    = apvts.getRawParameterValue ("reverbOn");
    pWetOnly     = apvts.getRawParameterValue ("wetOnly");
    pMasterVol   = apvts.getRawParameterValue ("masterVol");
}

SanctuaryKeys88FXAudioProcessor::~SanctuaryKeys88FXAudioProcessor() = default;

juce::AudioProcessorValueTreeState::ParameterLayout SanctuaryKeys88FXAudioProcessor::createParameterLayout()
{
    std::vector<std::unique_ptr<juce::RangedAudioParameter>> params;

    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "swellPct", 1 }, "Swell Filter", 0.0f, 100.0f, 88.0f));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "drivePct", 1 }, "Tube Warmth", 0.0f, 100.0f, 0.0f));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "eqLowDb", 1 }, "EQ Low (140Hz)", -12.0f, 12.0f, 1.5f));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "eqMidDb", 1 }, "EQ Mid (950Hz)", -12.0f, 12.0f, -1.0f));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "eqHighDb", 1 }, "EQ High (4.8kHz)", -12.0f, 12.0f, 1.0f));

    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "chorusMix", 1 }, "Chorus Mix", 0.0f, 100.0f, 18.0f));
    params.push_back (std::make_unique<juce::AudioParameterBool> (
        juce::ParameterID { "chorusOn", 1 }, "Chorus Active", true));

    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "delayMix", 1 }, "Tape Delay Mix", 0.0f, 85.0f, 26.0f));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "delayFb", 1 }, "Delay Feedback", 0.0f, 80.0f, 38.0f));
    params.push_back (std::make_unique<juce::AudioParameterChoice> (
        juce::ParameterID { "delaySubdiv", 1 }, "Delay Subdivision",
        juce::StringArray { "1/4 Note", "Dotted 1/8", "1/8 Note", "1/16 Note" }, 1));
    params.push_back (std::make_unique<juce::AudioParameterBool> (
        juce::ParameterID { "delayOn", 1 }, "Delay Active", true));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "manualBpm", 1 }, "Manual BPM", 45.0f, 180.0f, 76.0f));
    params.push_back (std::make_unique<juce::AudioParameterBool> (
        juce::ParameterID { "syncHostBpm", 1 }, "Sync DAW Tempo", true));

    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "reverbMix", 1 }, "Cathedral Reverb", 0.0f, 100.0f, 44.0f));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "reverbSize", 1 }, "Reverb Size", 10.0f, 100.0f, 84.0f));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "reverbDamp", 1 }, "Reverb Damping", 0.0f, 100.0f, 42.0f));
    params.push_back (std::make_unique<juce::AudioParameterBool> (
        juce::ParameterID { "reverbOn", 1 }, "Reverb Active", true));

    params.push_back (std::make_unique<juce::AudioParameterBool> (
        juce::ParameterID { "wetOnly", 1 }, "100% Wet Aux Send", false));
    params.push_back (std::make_unique<juce::AudioParameterFloat> (
        juce::ParameterID { "masterVol", 1 }, "Master Output", 0.0f, 120.0f, 95.0f));

    return { params.begin(), params.end() };
}

void SanctuaryKeys88FXAudioProcessor::prepareToPlay (double sampleRate, int samplesPerBlock)
{
    currentSampleRate = sampleRate > 8000.0 ? sampleRate : 48000.0;

    juce::dsp::ProcessSpec spec;
    spec.sampleRate = currentSampleRate;
    spec.maximumBlockSize = static_cast<juce::uint32> (std::max (1, samplesPerBlock));
    spec.numChannels = 2;

    swellFilter.prepare (spec);
    swellFilter.setType (juce::dsp::StateVariableTPTFilterType::lowpass);
    swellFilter.setResonance (0.75f);
    smoothedSwellHz.reset (currentSampleRate, 0.02);
    smoothedSwellHz.setCurrentAndTargetValue (8200.0f);

    juce::dsp::ProcessSpec monoSpec = spec;
    monoSpec.numChannels = 1;
    eqLowL.prepare (monoSpec);  eqLowR.prepare (monoSpec);
    eqMidL.prepare (monoSpec);  eqMidR.prepare (monoSpec);
    eqHighL.prepare (monoSpec); eqHighR.prepare (monoSpec);
    lastLowDb = lastMidDb = lastHighDb = -999.0f;
    updateEQCoefficientsIfNeeded (pEqLowDb->load(), pEqMidDb->load(), pEqHighDb->load());

    chorus.prepare (spec);
    chorus.setRate (0.65f);
    chorus.setDepth (0.18f);
    chorus.setCentreDelay (14.0f);
    chorus.setFeedback (0.08f);

    delayL.prepare (monoSpec);
    delayR.prepare (monoSpec);
    delayL.reset();
    delayR.reset();
    delayLpStateL = 0.0f;
    delayLpStateR = 0.0f;
    smoothedDelaySamples.reset (currentSampleRate, 0.04);
    smoothedDelaySamples.setCurrentAndTargetValue (static_cast<float> ((60.0 / 76.0) * 0.75 * currentSampleRate));

    reverb.prepare (spec);
    reverb.reset();

    wetScratchBuffer.setSize (2, std::max (64, samplesPerBlock), false, true, true);
    dryScratchBuffer.setSize (2, std::max (64, samplesPerBlock), false, true, true);

    // Explicitly advertise 0 samples of algorithmic plugin latency to Waveform / DAW
    setLatencySamples (0);
}

void SanctuaryKeys88FXAudioProcessor::releaseResources()
{
    swellFilter.reset();
    chorus.reset();
    delayL.reset();
    delayR.reset();
    reverb.reset();
}

bool SanctuaryKeys88FXAudioProcessor::isBusesLayoutSupported (const BusesLayout& layouts) const
{
    if (layouts.getMainOutputChannelSet() != juce::AudioChannelSet::mono()
        && layouts.getMainOutputChannelSet() != juce::AudioChannelSet::stereo())
        return false;

    return layouts.getMainOutputChannelSet() == layouts.getMainInputChannelSet();
}

void SanctuaryKeys88FXAudioProcessor::updateEQCoefficientsIfNeeded (float lowDb, float midDb, float highDb)
{
    if (std::abs (lowDb - lastLowDb) > 0.02f)
    {
        lastLowDb = lowDb;
        auto c = juce::dsp::IIR::Coefficients<float>::makeLowShelf (
            currentSampleRate, 140.0, 0.707f, juce::Decibels::decibelsToGain (lowDb));
        eqLowL.coefficients = c;
        eqLowR.coefficients = c;
    }
    if (std::abs (midDb - lastMidDb) > 0.02f)
    {
        lastMidDb = midDb;
        auto c = juce::dsp::IIR::Coefficients<float>::makePeakFilter (
            currentSampleRate, 950.0, 0.9f, juce::Decibels::decibelsToGain (midDb));
        eqMidL.coefficients = c;
        eqMidR.coefficients = c;
    }
    if (std::abs (highDb - lastHighDb) > 0.02f)
    {
        lastHighDb = highDb;
        auto c = juce::dsp::IIR::Coefficients<float>::makeHighShelf (
            currentSampleRate, 4800.0, 0.707f, juce::Decibels::decibelsToGain (highDb));
        eqHighL.coefficients = c;
        eqHighR.coefficients = c;
    }
}

void SanctuaryKeys88FXAudioProcessor::processBlock (juce::AudioBuffer<float>& buffer, juce::MidiBuffer& midiMessages)
{
    juce::ScopedNoDenormals noDenormals;

    const int numSamples = buffer.getNumSamples();
    const int numCh = buffer.getNumChannels();
    if (numSamples <= 0 || numCh <= 0)
        return;

    // 1. Live MIDI CC1 (Mod Wheel) & CC11 (Expression Pedal) control Swell Filter directly in DAW!
    for (const auto metadata : midiMessages)
    {
        const auto msg = metadata.getMessage();
        if (msg.isController())
        {
            const int cc = msg.getControllerNumber();
            if (cc == 1 || cc == 11)
            {
                const float norm = static_cast<float> (msg.getControllerValue()) / 127.0f;
                if (auto* param = apvts.getParameter ("swellPct"))
                    param->setValueNotifyingHost (norm);
            }
        }
    }

    // 2. Sync Tempo from Tracktion Waveform / DAW Playhead
    double bpm = static_cast<double> (pManualBpm->load());
    if (pSyncHostBpm->load() > 0.5f)
    {
        if (auto* ph = getPlayHead())
        {
            if (auto pos = ph->getPosition())
            {
                if (auto hostBpm = pos->getBpm())
                {
                    if (*hostBpm >= 30.0 && *hostBpm <= 260.0)
                        bpm = *hostBpm;
                }
            }
        }
    }
    lastHostBpm.store (bpm, std::memory_order_relaxed);

    // 3. Swell Filter Cutoff (260 Hz – 14,000 Hz exponential)
    const float swellNorm = std::clamp (pSwellPct->load() * 0.01f, 0.0f, 1.0f);
    const float targetCutoff = 260.0f * std::pow (14000.0f / 260.0f, swellNorm);
    smoothedSwellHz.setTargetValue (targetCutoff);

    const float drivePct = pDrivePct->load();
    const bool useDrive = drivePct > 0.5f;
    const float driveAmt = 1.0f + (drivePct * 0.01f) * 3.5f;
    const float driveNorm = useDrive ? (1.0f / std::tanh (driveAmt)) : 1.0f;

    updateEQCoefficientsIfNeeded (pEqLowDb->load(), pEqMidDb->load(), pEqHighDb->load());

    // Process Swell + Tube Warmth + 3-Band EQ per sample
    float* chL = buffer.getWritePointer (0);
    float* chR = numCh > 1 ? buffer.getWritePointer (1) : nullptr;

    for (int i = 0; i < numSamples; ++i)
    {
        const float hz = smoothedSwellHz.getNextValue();
        swellFilter.setCutoffFrequency (hz);

        const float rawL = std::isfinite (chL[i]) ? chL[i] : 0.0f;
        float sL = swellFilter.processSample (0, rawL);
        if (useDrive) sL = std::tanh (sL * driveAmt) * driveNorm;
        sL = eqHighL.processSample (eqMidL.processSample (eqLowL.processSample (sL)));
        chL[i] = sL;

        if (chR != nullptr)
        {
            const float rawR = std::isfinite (chR[i]) ? chR[i] : 0.0f;
            float sR = swellFilter.processSample (1, rawR);
            if (useDrive) sR = std::tanh (sR * driveAmt) * driveNorm;
            sR = eqHighR.processSample (eqMidR.processSample (eqLowR.processSample (sR)));
            chR[i] = sR;
        }
    }

    // Preserve dry signal for 100% Wet Aux Send / Return mode
    const bool wetOnly = pWetOnly->load() > 0.5f;
    if (dryScratchBuffer.getNumSamples() < numSamples)
        dryScratchBuffer.setSize (2, numSamples, false, false, true);
    if (wetScratchBuffer.getNumSamples() < numSamples)
        wetScratchBuffer.setSize (2, numSamples, false, false, true);

    dryScratchBuffer.copyFrom (0, 0, buffer, 0, 0, numSamples);
    if (numCh > 1)
        dryScratchBuffer.copyFrom (1, 0, buffer, 1, 0, numSamples);
    else
        dryScratchBuffer.copyFrom (1, 0, buffer, 0, 0, numSamples);

    // 4. Analog Stereo Chorus (preserves wet-only difference cleanly in Aux Send/Return mode)
    const bool chorusActive = (pChorusOn->load() > 0.5f) && (pChorusMix->load() > 0.5f);
    if (chorusActive)
    {
        const float chMix = std::clamp (pChorusMix->load() * 0.01f, 0.0f, 1.0f) * 0.65f;
        chorus.setMix (wetOnly ? 1.0f : chMix);
        juce::dsp::AudioBlock<float> block (buffer);
        juce::dsp::ProcessContextReplacing<float> ctx (block);
        chorus.process (ctx);
        if (wetOnly)
        {
            buffer.applyGain (chMix);
        }
    }
    else if (wetOnly)
    {
        buffer.clear();
    }

    // 5. BPM-Synced Warm Tape Delay (reads pre-fx dryScratchBuffer in wetOnly mode so both Chorus & Delay work cleanly)
    static constexpr double subdivMults[4] = { 1.0, 0.75, 0.5, 0.25 };
    const int subIdx = std::clamp (static_cast<int> (std::lround (pDelaySubdiv->load())), 0, 3);
    const double delaySec = std::clamp ((60.0 / bpm) * subdivMults[subIdx], 0.03, 2.2);
    smoothedDelaySamples.setTargetValue (static_cast<float> (delaySec * currentSampleRate));

    const bool delayActive = (pDelayOn->load() > 0.5f) && (pDelayMix->load() > 0.5f);
    const float delayMixGain = delayActive ? (std::clamp (pDelayMix->load() * 0.01f, 0.0f, 0.85f) * 0.68f) : 0.0f;
    const float fbGain = std::clamp (pDelayFb->load() * 0.01f, 0.0f, 0.80f);

    if (delayActive)
    {
        const float* dryL = dryScratchBuffer.getReadPointer (0);
        const float* dryR = dryScratchBuffer.getReadPointer (1);
        for (int i = 0; i < numSamples; ++i)
        {
            const float dSamp = std::clamp (smoothedDelaySamples.getNextValue(), 1.0f, static_cast<float> (maxDelaySamples - 4));
            const float dSampR = std::clamp (dSamp * 1.015f, 1.0f, static_cast<float> (maxDelaySamples - 4));

            const float srcL = wetOnly ? dryL[i] : chL[i];
            float tapL = delayL.popSample (0, dSamp);
            if (!std::isfinite (tapL)) tapL = 0.0f;
            delayLpStateL = delayLpStateL * 0.64f + tapL * 0.36f;
            if (!std::isfinite (delayLpStateL)) delayLpStateL = 0.0f;
            delayL.pushSample (0, std::clamp (srcL + delayLpStateL * fbGain, -2.0f, 2.0f));
            chL[i] = chL[i] + delayLpStateL * delayMixGain;

            if (chR != nullptr)
            {
                const float srcR = wetOnly ? dryR[i] : chR[i];
                float tapR = delayR.popSample (0, dSampR);
                if (!std::isfinite (tapR)) tapR = 0.0f;
                delayLpStateR = delayLpStateR * 0.64f + tapR * 0.36f;
                if (!std::isfinite (delayLpStateR)) delayLpStateR = 0.0f;
                delayR.pushSample (0, std::clamp (srcR + delayLpStateR * fbGain, -2.0f, 2.0f));
                chR[i] = chR[i] + delayLpStateR * delayMixGain;
            }
        }
    }

    // 6. Worship Cathedral Reverb (fed from pre-delay/chorus stereo bus so reverb blooms cleanly)
    if (pReverbOn->load() > 0.5f && pReverbMix->load() > 0.5f)
    {
        juce::dsp::Reverb::Parameters rp;
        rp.roomSize = std::clamp (pReverbSize->load() * 0.01f, 0.1f, 0.99f);
        rp.damping  = std::clamp (pReverbDamp->load() * 0.01f, 0.0f, 1.0f);
        rp.wetLevel = std::clamp (pReverbMix->load() * 0.01f, 0.0f, 1.0f) * 0.65f;
        rp.dryLevel = 0.0f;
        rp.width    = 1.0f;
        rp.freezeMode = 0.0f;
        reverb.setParameters (rp);

        wetScratchBuffer.copyFrom (0, 0, dryScratchBuffer, 0, 0, numSamples);
        wetScratchBuffer.copyFrom (1, 0, dryScratchBuffer, 1, 0, numSamples);

        juce::dsp::AudioBlock<float> revBlock (wetScratchBuffer.getArrayOfWritePointers(), 2, static_cast<size_t> (numSamples));
        juce::dsp::ProcessContextReplacing<float> revCtx (revBlock);
        reverb.process (revCtx);

        buffer.addFrom (0, 0, wetScratchBuffer, 0, 0, numSamples, 0.85f);
        if (numCh > 1)
            buffer.addFrom (1, 0, wetScratchBuffer, 1, 0, numSamples, 0.85f);
    }

    // 7. Master Output Gain, NaN/Inf Guard & Transparent Zero-Latency Soft-Knee Ceiling
    const float masterGain = std::clamp (pMasterVol->load() * 0.01f, 0.0f, 1.25f);
    constexpr float kKnee = 0.80f;
    constexpr float kHeadroom = 0.18f;
    for (int ch = 0; ch < numCh; ++ch)
    {
        float* data = buffer.getWritePointer (ch);
        for (int i = 0; i < numSamples; ++i)
        {
            float x = data[i] * masterGain;
            if (!std::isfinite (x)) { data[i] = 0.0f; continue; }
            const float ax = std::abs (x);
            if (ax <= kKnee)
            {
                data[i] = x;
            }
            else
            {
                const float y = kKnee + kHeadroom * std::tanh ((ax - kKnee) / kHeadroom);
                data[i] = (x < 0.0f) ? -y : y;
            }
        }
    }
}

void SanctuaryKeys88FXAudioProcessor::applyWorshipPreset (int presetIndex)
{
    auto setParam = [this] (const char* id, float plainVal)
    {
        if (auto* p = apvts.getParameter (id))
            p->setValueNotifyingHost (p->convertTo0to1 (plainVal));
    };

    switch (presetIndex)
    {
        case 0: // Arena Cathedral
            setParam ("swellPct", 90.0f); setParam ("drivePct", 0.0f);
            setParam ("eqLowDb", 1.5f);   setParam ("eqMidDb", -1.0f); setParam ("eqHighDb", 1.5f);
            setParam ("chorusOn", 1.0f);  setParam ("chorusMix", 16.0f);
            setParam ("delayOn", 1.0f);   setParam ("delayMix", 28.0f); setParam ("delayFb", 40.0f); setParam ("delaySubdiv", 1.0f);
            setParam ("reverbOn", 1.0f);  setParam ("reverbMix", 52.0f); setParam ("reverbSize", 88.0f); setParam ("reverbDamp", 40.0f);
            break;
        case 1: // Intimate Felt Altar
            setParam ("swellPct", 62.0f); setParam ("drivePct", 6.0f);
            setParam ("eqLowDb", 2.0f);   setParam ("eqMidDb", 0.0f); setParam ("eqHighDb", -2.5f);
            setParam ("chorusOn", 0.0f);  setParam ("chorusMix", 0.0f);
            setParam ("delayOn", 1.0f);   setParam ("delayMix", 18.0f); setParam ("delayFb", 32.0f); setParam ("delaySubdiv", 0.0f);
            setParam ("reverbOn", 1.0f);  setParam ("reverbMix", 58.0f); setParam ("reverbSize", 82.0f); setParam ("reverbDamp", 65.0f);
            break;
        case 2: // Shimmer Dotted-8th Lead
            setParam ("swellPct", 96.0f); setParam ("drivePct", 8.0f);
            setParam ("eqLowDb", -1.0f);  setParam ("eqMidDb", 1.0f); setParam ("eqHighDb", 3.0f);
            setParam ("chorusOn", 1.0f);  setParam ("chorusMix", 28.0f);
            setParam ("delayOn", 1.0f);   setParam ("delayMix", 40.0f); setParam ("delayFb", 52.0f); setParam ("delaySubdiv", 1.0f);
            setParam ("reverbOn", 1.0f);  setParam ("reverbMix", 64.0f); setParam ("reverbSize", 94.0f); setParam ("reverbDamp", 25.0f);
            break;
        case 3: // Warm Tape Rhodes Chorus
            setParam ("swellPct", 78.0f); setParam ("drivePct", 16.0f);
            setParam ("eqLowDb", 2.5f);   setParam ("eqMidDb", 0.5f); setParam ("eqHighDb", 0.0f);
            setParam ("chorusOn", 1.0f);  setParam ("chorusMix", 42.0f);
            setParam ("delayOn", 1.0f);   setParam ("delayMix", 22.0f); setParam ("delayFb", 30.0f); setParam ("delaySubdiv", 2.0f);
            setParam ("reverbOn", 1.0f);  setParam ("reverbMix", 32.0f); setParam ("reverbSize", 68.0f); setParam ("reverbDamp", 55.0f);
            break;
        default: // Clean Studio Console
            setParam ("swellPct", 100.0f); setParam ("drivePct", 0.0f);
            setParam ("eqLowDb", 0.0f);    setParam ("eqMidDb", 0.0f); setParam ("eqHighDb", 0.0f);
            setParam ("chorusOn", 0.0f);   setParam ("chorusMix", 0.0f);
            setParam ("delayOn", 0.0f);    setParam ("delayMix", 0.0f);
            setParam ("reverbOn", 1.0f);   setParam ("reverbMix", 18.0f); setParam ("reverbSize", 55.0f); setParam ("reverbDamp", 50.0f);
            break;
    }
}

juce::AudioProcessorEditor* SanctuaryKeys88FXAudioProcessor::createEditor()
{
    return new SanctuaryKeys88FXAudioProcessorEditor (*this);
}

void SanctuaryKeys88FXAudioProcessor::getStateInformation (juce::MemoryBlock& destData)
{
    auto state = apvts.copyState();
    std::unique_ptr<juce::XmlElement> xml (state.createXml());
    copyXmlToBinary (*xml, destData);
}

void SanctuaryKeys88FXAudioProcessor::setStateInformation (const void* data, int sizeInBytes)
{
    std::unique_ptr<juce::XmlElement> xmlState (getXmlFromBinary (data, sizeInBytes));
    if (xmlState != nullptr && xmlState->hasTagName (apvts.state.getType()))
        apvts.replaceState (juce::ValueTree::fromXml (*xmlState));
}

juce::AudioProcessor* JUCE_CALLTYPE createPluginFilter()
{
    return new SanctuaryKeys88FXAudioProcessor();
}
