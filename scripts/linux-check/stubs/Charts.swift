import SwiftUI
public protocol ChartContent {}
public struct PlottableValue<V> { public static func value(_ label: String, _ v: V) -> PlottableValue<V> { PlottableValue() }
    public static func value(_ label: String, _ v: V, unit: Calendar.Component) -> PlottableValue<V> { PlottableValue() } }
public enum InterpolationMethod { case monotone, linear }
public struct Mark: ChartContent {
    public func foregroundStyle<S: ShapeStyle>(_ s: S) -> Mark { self }
    public func interpolationMethod(_ m: InterpolationMethod) -> Mark { self }
    public func lineStyle(_ s: StrokeStyle) -> Mark { self }
    public func symbolSize(_ s: CGFloat) -> Mark { self }
    public func cornerRadius(_ r: CGFloat) -> Mark { self }
}
public func LineMark<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>) -> Mark { Mark() }
public func AreaMark<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>) -> Mark { Mark() }
public func PointMark<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>) -> Mark { Mark() }
public func BarMark<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>) -> Mark { Mark() }
public struct ChartGroup: ChartContent {}
@resultBuilder public enum ChartContentBuilder {
    public static func buildBlock(_ c: any ChartContent...) -> ChartGroup { ChartGroup() }
    public static func buildEither(first: any ChartContent) -> ChartGroup { ChartGroup() }
    public static func buildEither(second: any ChartContent) -> ChartGroup { ChartGroup() }
}
public struct ScaleDomain { public static func automatic(includesZero: Bool) -> ScaleDomain { ScaleDomain() } }
public struct Chart: View {
    public init<Data: RandomAccessCollection>(_ data: Data, @ChartContentBuilder content: @escaping (Data.Element) -> ChartGroup) where Data.Element: Identifiable {}
    public var body: Never { fatalError() }
}
extension View { public func chartYScale(domain: ScaleDomain) -> Self { self } }
