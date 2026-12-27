// Pictures with holes, such as leaves: how many of the four samples of a dot are covered. The edge stays sharp from near and soft at the rim.
int cut_samples(float solid, float limit, float change) {
    const int samples[5] = int[](0, 1, 9, 11, 15);
    return samples[int(clamp((solid - limit) / max(change, 0.0001) + 0.5, 0.0, 1.0) * 4.0 + 0.5)];
}
