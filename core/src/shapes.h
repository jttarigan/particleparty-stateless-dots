#pragma once
namespace pp {
struct ShapeInfo {
    const char* name;
    float dotWeight;   // relative dots per unit of scale
    float extent;      // collision radius in shape units
};
const ShapeInfo& shapeInfo(unsigned id);
}
