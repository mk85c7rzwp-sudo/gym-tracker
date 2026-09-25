// Stub SwiftUI volontairement permissif : sert uniquement à typer l'usage de NOS types dans les vues.
@_exported import Foundation
@_exported import Observation

@MainActor @preconcurrency public protocol View {
    associatedtype Body: View
    @ViewBuilder var body: Body { get }
}
extension Never: View { public typealias Body = Never; public var body: Never { fatalError() } }
public struct EmptyView: View { public init() {}; public var body: Never { fatalError() } }
public struct TupleView<T>: View { public init() {}; public var body: Never { fatalError() } }
public struct ConditionalContent<A, B>: View { public var body: Never { fatalError() } }
public struct AnyView: View { public init<V: View>(_ v: V) {}; public var body: Never { fatalError() } }
extension Optional: View where Wrapped: View { public var body: Never { fatalError() } }

@resultBuilder public enum ViewBuilder {
    public static func buildExpression<V: View>(_ v: V) -> V { v }
    public static func buildBlock() -> EmptyView { EmptyView() }
    public static func buildBlock<V: View>(_ v: V) -> V { v }
    public static func buildBlock<each V: View>(_ v: repeat each V) -> TupleView<(repeat each V)> { TupleView() }
    public static func buildIf<V: View>(_ v: V?) -> V? { v }
    public static func buildEither<A: View, B: View>(first: A) -> ConditionalContent<A, B> { fatalError() }
    public static func buildEither<A: View, B: View>(second: B) -> ConditionalContent<A, B> { fatalError() }
    public static func buildLimitedAvailability<V: View>(_ v: V) -> AnyView { AnyView(v) }
}

// MARK: Valeurs
public enum Visibility { case automatic, visible, hidden }
public enum ColorScheme { case light, dark }
public enum ScenePhase { case active, inactive, background }
public enum EditMode { case inactive, active, transient; public var isEditing: Bool { self == .active } }
public enum Edge { case top, bottom, leading, trailing; public struct Set: OptionSet { public let rawValue: Int; public init(rawValue: Int) { self.rawValue = rawValue }
    public static let top = Set(rawValue: 1), bottom = Set(rawValue: 2), leading = Set(rawValue: 4), trailing = Set(rawValue: 8), all = Set(rawValue: 15), horizontal = Set(rawValue: 12), vertical = Set(rawValue: 3) } }
public enum HorizontalEdge { case leading, trailing }
public enum VerticalAlignment { case top, center, bottom, firstTextBaseline }
public enum HorizontalAlignment { case leading, center, trailing }
public struct Alignment { public static let top = Alignment(), bottom = Alignment(), leading = Alignment(), trailing = Alignment(), center = Alignment(), topLeading = Alignment() }
public enum Axis { case horizontal, vertical; public struct Set: OptionSet { public let rawValue: Int; public init(rawValue: Int) { self.rawValue = rawValue }
    public static let horizontal = Set(rawValue: 1), vertical = Set(rawValue: 2) } }
public struct EdgeInsets { public init() {}; public init(top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) {} }
public enum RoundedCornerStyle { case circular, continuous }
public struct Angle { public static func degrees(_ d: Double) -> Angle { Angle() } }
public enum ButtonRole { case destructive, cancel }
public struct AccessibilityTraits: OptionSet { public let rawValue: Int; public init(rawValue: Int) { self.rawValue = rawValue }
    public static let isButton = AccessibilityTraits(rawValue: 1), isSelected = AccessibilityTraits(rawValue: 2) }
public enum AccessibilityChildBehavior { case ignore, combine, contain }
public enum TextInputAutocapitalization { case sentences, words, never, characters }
public enum SubmitLabel { case done, next }
public enum ScrollDismissesKeyboardMode { case immediately, interactively, automatic }
public enum SearchFieldPlacement { case automatic; public enum NavigationBarDrawerDisplayMode { case automatic, always }
    public static func navigationBarDrawer(displayMode: NavigationBarDrawerDisplayMode) -> SearchFieldPlacement { .automatic } }
public struct PresentationDetent: Hashable { public static let medium = PresentationDetent(), large = PresentationDetent(); public static func height(_ h: CGFloat) -> PresentationDetent { PresentationDetent() } }
public enum ToolbarItemPlacement { case topBarLeading, topBarTrailing, primaryAction, cancellationAction, confirmationAction }
public enum TitleDisplayMode { case inline, large, automatic }
public struct ContentTransition { public static func numericText(countsDown: Bool = false) -> ContentTransition { ContentTransition() } }
public struct AnyTransition { public static let opacity = AnyTransition(); public static func move(edge: Edge) -> AnyTransition { AnyTransition() }
    public func combined(with other: AnyTransition) -> AnyTransition { self } }
public struct Animation { public static let snappy = Animation(); public static func snappy(duration: Double) -> Animation { Animation() }
    public static func spring(response: Double, dampingFraction: Double) -> Animation { Animation() } }
public func withAnimation<R>(_ a: Animation? = nil, _ body: () throws -> R) rethrows -> R { try body() }
public struct StrokeStyle { public init(lineWidth: CGFloat = 1, lineCap: CGLineCap = .butt) {} }
public enum CGLineCap { case butt, round }
public struct ProposedViewSize { public static let unspecified = ProposedViewSize(); public var width: CGFloat?; public init() {}; public init(_ s: CGSize) {} }

// MARK: Styles
public protocol ShapeStyle {}
public struct Color: ShapeStyle, View, Equatable {
    public init(red: Double, green: Double, blue: Double) {}
    public static let white = Color(red: 1, green: 1, blue: 1), black = Color(red: 0, green: 0, blue: 0), clear = Color(red: 0, green: 0, blue: 0), orange = Color(red: 1, green: 0.5, blue: 0)
    public func opacity(_ o: Double) -> Color { self }
    public var gradient: AnyGradient { AnyGradient() }
    public var body: Never { fatalError() }
}
public struct AnyGradient: ShapeStyle {}
public struct LinearGradient: ShapeStyle, View { public init(colors: [Color], startPoint: UnitPoint, endPoint: UnitPoint) {}; public var body: Never { fatalError() } }
public struct UnitPoint { public static let top = UnitPoint(), bottom = UnitPoint() }
public struct Material: ShapeStyle {}
extension ShapeStyle where Self == Material { public static var ultraThinMaterial: Material { Material() } }

public struct Font {
    public enum TextStyle { case largeTitle, title, title2, title3, headline, subheadline, body, callout, footnote, caption, caption2 }
    public struct Weight { public static let regular = Weight(), medium = Weight(), semibold = Weight(), bold = Weight(), heavy = Weight(), black = Weight() }
    public enum Design { case `default`, rounded, monospaced }
    public static func system(size: CGFloat, weight: Weight? = nil, design: Design? = nil) -> Font { Font() }
    public static func system(_ style: TextStyle, design: Design? = nil, weight: Weight? = nil) -> Font { Font() }
    public func monospacedDigit() -> Font { self }
    public func weight(_ w: Weight) -> Font { self }
    public static let largeTitle = Font(), title = Font(), title2 = Font(), title3 = Font(), headline = Font(), subheadline = Font(), body = Font(), callout = Font(), footnote = Font(), caption = Font(), caption2 = Font()
}

// MARK: Property wrappers
@propertyWrapper @dynamicMemberLookup public struct Binding<Value> {
    public init(get: @escaping () -> Value, set: @escaping (Value) -> Void) {}
    public static func constant(_ v: Value) -> Binding<Value> { fatalError() }
    public var wrappedValue: Value { get { fatalError() } nonmutating set {} }
    public var projectedValue: Binding<Value> { self }
    public subscript<T>(dynamicMember kp: WritableKeyPath<Value, T>) -> Binding<T> { fatalError() }
}
@propertyWrapper public struct State<Value> {
    public init(wrappedValue: Value) {}
    public init(initialValue: Value) {}
    public init<T>() where Value == T? {}
    public var wrappedValue: Value { get { fatalError() } nonmutating set {} }
    public var projectedValue: Binding<Value> { fatalError() }
}
@propertyWrapper @dynamicMemberLookup public struct Bindable<Value: AnyObject> {
    public init(wrappedValue: Value) {}
    public var wrappedValue: Value { fatalError() }
    public var projectedValue: Bindable<Value> { self }
    public subscript<T>(dynamicMember kp: ReferenceWritableKeyPath<Value, T>) -> Binding<T> { fatalError() }
}
@propertyWrapper public struct FocusState<Value: Hashable> {
    public init() where Value == Bool {}
    public var wrappedValue: Value { get { fatalError() } nonmutating set {} }
    public var projectedValue: SwiftUI.Binding<Value> { fatalError() }
}
@propertyWrapper public struct AppStorage<Value> {
    public init(wrappedValue: Value, _ key: String) {}
    public var wrappedValue: Value { get { fatalError() } nonmutating set {} }
    public var projectedValue: Binding<Value> { fatalError() }
}
public struct DismissAction { public func callAsFunction() {} }
public struct EnvironmentValues {
    public var dismiss: DismissAction { DismissAction() }
    public var scenePhase: ScenePhase { get { .active } set {} }
    public var editMode: Binding<EditMode>? { get { nil } set {} }
}
@propertyWrapper public struct Environment<Value> {
    public init(_ kp: KeyPath<EnvironmentValues, Value>) {}
    public init(_ type: Value.Type) where Value: AnyObject & Observable {}
    public var wrappedValue: Value { fatalError() }
}

// MARK: Vues
public struct Text: View {
    public init(_ s: String) {}
    public init<S: StringProtocol>(_ s: S) {}
    public var body: Never { fatalError() }
}
public struct Image: View { public init(systemName: String) {}; public var body: Never { fatalError() } }
public struct Label<Title: View, Icon: View>: View {
    public init(_ title: String, systemImage: String) where Title == Text, Icon == Image {}
    public init(@ViewBuilder title: () -> Title, @ViewBuilder icon: () -> Icon) {}
    public var body: Never { fatalError() }
}
public struct Button<L: View>: View {
    public init(action: @escaping () -> Void, @ViewBuilder label: () -> L) {}
    public init(role: ButtonRole?, action: @escaping () -> Void, @ViewBuilder label: () -> L) {}
    public init(_ title: String, action: @escaping () -> Void) where L == Text {}
    public init(_ title: String, role: ButtonRole?, action: @escaping () -> Void) where L == Text {}
    public init(_ title: String, systemImage: String, action: @escaping () -> Void) where L == Label<Text, Image> {}
    public init(_ title: String, systemImage: String, role: ButtonRole?, action: @escaping () -> Void) where L == Label<Text, Image> {}
    public var body: Never { fatalError() }
}
public struct HStack<C: View>: View { public init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct VStack<C: View>: View { public init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct ZStack<C: View>: View { public init(@ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct Group<C: View>: View { public init(@ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct Spacer: View { public init(minLength: CGFloat? = nil) {}; public var body: Never { fatalError() } }
public struct List<C: View>: View { public init(@ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct Section<C: View>: View {
    public init(@ViewBuilder content: () -> C) {}
    public init(_ title: String, @ViewBuilder content: () -> C) {}
    public init<H: View>(@ViewBuilder content: () -> C, @ViewBuilder header: () -> H) {}
    public init<F: View>(@ViewBuilder content: () -> C, @ViewBuilder footer: () -> F) {}
    public init<H: View, F: View>(@ViewBuilder content: () -> C, @ViewBuilder header: () -> H, @ViewBuilder footer: () -> F) {}
    public var body: Never { fatalError() }
}
public struct ForEach<Data: RandomAccessCollection, ID: Hashable, C: View>: View {
    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder content: @escaping (Data.Element) -> C) {}
    public init(_ data: Data, @ViewBuilder content: @escaping (Data.Element) -> C) where Data.Element: Identifiable, ID == Data.Element.ID {}
    public func onDelete(perform: @escaping (IndexSet) -> Void) -> ForEach { self }
    public func onMove(perform: @escaping (IndexSet, Int) -> Void) -> ForEach { self }
    public var body: Never { fatalError() }
}
public struct NavigationStack<C: View>: View { public init(@ViewBuilder root: () -> C) {}; public var body: Never { fatalError() } }
public struct NavigationLink<L: View, D: View>: View {
    public init(@ViewBuilder destination: () -> D, @ViewBuilder label: () -> L) {}
    public init<V: Hashable>(value: V, @ViewBuilder label: () -> L) where D == Never {}
    public var body: Never { fatalError() }
}
public struct ScrollView<C: View>: View { public init(_ axes: Axis.Set = .vertical, @ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct ScrollViewProxy { public func scrollTo<ID: Hashable>(_ id: ID, anchor: UnitPoint? = nil) {} }
extension UnitPoint { public static let center = UnitPoint() }
public struct ScrollViewReader<C: View>: View { public init(@ViewBuilder content: @escaping (ScrollViewProxy) -> C) {}; public var body: Never { fatalError() } }
public struct GridItem { public enum Size { case flexible(minimum: CGFloat = 10, maximum: CGFloat = .infinity) }
    public init(_ size: Size, spacing: CGFloat? = nil, alignment: Alignment? = nil) {} }
public struct LazyVGrid<C: View>: View { public init(columns: [GridItem], spacing: CGFloat? = nil, @ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct Menu<L: View, C: View>: View { public init(@ViewBuilder content: () -> C, @ViewBuilder label: () -> L) {}; public var body: Never { fatalError() } }
public struct Picker<Sel: Hashable, C: View>: View { public init(_ title: String, selection: Binding<Sel>, @ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct TextField: View {
    public init(_ title: String, text: Binding<String>) {}
    public init(_ title: String, text: Binding<String>, axis: Axis) {}
    public var body: Never { fatalError() }
}
public struct TimelineViewDefaultContext { public var date: Date { Date() } }
public struct PeriodicTimelineSchedule { }
extension PeriodicTimelineSchedule { public static func periodic(from: Date, by: TimeInterval) -> PeriodicTimelineSchedule { PeriodicTimelineSchedule() } }
public struct TimelineView<C: View>: View { public init(_ s: PeriodicTimelineSchedule, @ViewBuilder content: @escaping (TimelineViewDefaultContext) -> C) {}; public var body: Never { fatalError() } }
public struct GeometryProxy { public var size: CGSize { .zero } }
public struct GeometryReader<C: View>: View { public init(@ViewBuilder content: @escaping (GeometryProxy) -> C) {}; public var body: Never { fatalError() } }
public struct ContentUnavailableView<L: View, D: View, A: View>: View {
    public init(_ title: String, systemImage: String, description: Text? = nil) where L == Label<Text, Image>, D == Text?, A == EmptyView {}
    public init(@ViewBuilder label: () -> L, @ViewBuilder description: () -> D, @ViewBuilder actions: () -> A) {}
    public init(@ViewBuilder label: () -> L, @ViewBuilder description: () -> D) where A == EmptyView {}
    public var body: Never { fatalError() }
}
extension ContentUnavailableView where L == EmptyView, D == EmptyView, A == EmptyView {
    public static func search(text: String) -> ContentUnavailableView { fatalError() }
}
extension ShapeStyle where Self == Color { public static var white: Color { .white }; public static var black: Color { .black }; public static var clear: Color { .clear }; public static var orange: Color { .orange } }
public struct TabView<Sel: Hashable, C: View>: View { public init(selection: Binding<Sel>, @ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct ToolbarItem<C: View>: View { public init(placement: ToolbarItemPlacement, @ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct Toggle: View { public init(_ title: String, isOn: Binding<Bool>) {}; public var body: Never { fatalError() } }
public struct Form<C: View>: View { public init(@ViewBuilder content: () -> C) {}; public var body: Never { fatalError() } }
public struct EditButton: View { public init() {}; public var body: Never { fatalError() } }

// MARK: Formes
public protocol Shape: View, ShapeStyle {}
extension Shape { public var body: Never { fatalError() }
    public func fill<S: ShapeStyle>(_ s: S) -> Self { self }
    public func stroke<S: ShapeStyle>(_ s: S, lineWidth: CGFloat = 1) -> Self { self }
    public func stroke<S: ShapeStyle>(_ s: S, style: StrokeStyle) -> Self { self }
    public func strokeBorder<S: ShapeStyle>(_ s: S, lineWidth: CGFloat = 1) -> Self { self }
    public func trim(from: CGFloat, to: CGFloat) -> Self { self } }
public struct RoundedRectangle: Shape { public init(cornerRadius: CGFloat, style: RoundedCornerStyle = .circular) {} }
public struct UnevenRoundedRectangle: Shape { public init(topLeadingRadius: CGFloat = 0, bottomLeadingRadius: CGFloat = 0, bottomTrailingRadius: CGFloat = 0, topTrailingRadius: CGFloat = 0, style: RoundedCornerStyle = .continuous) {} }
public struct Circle: Shape { public init() {} }
public struct Capsule: Shape { public init() {} }
public struct Rectangle: Shape { public init() {} }

// MARK: Styles de boutons / labels
public struct ButtonStyleConfiguration { public struct Label: View { public var body: Never { fatalError() } }
    public let label: Label; public let isPressed: Bool }
public protocol ButtonStyle { associatedtype Body: View; typealias Configuration = ButtonStyleConfiguration
    @ViewBuilder @MainActor func makeBody(configuration: Configuration) -> Body }
public struct PlainButtonStyle: ButtonStyle { public func makeBody(configuration: Configuration) -> EmptyView { EmptyView() } }
public struct BorderedButtonStyle: ButtonStyle { public func makeBody(configuration: Configuration) -> EmptyView { EmptyView() } }
public struct BorderedProminentButtonStyle: ButtonStyle { public func makeBody(configuration: Configuration) -> EmptyView { EmptyView() } }
extension ButtonStyle where Self == PlainButtonStyle { public static var plain: PlainButtonStyle { PlainButtonStyle() } }
extension ButtonStyle where Self == BorderedButtonStyle { public static var bordered: BorderedButtonStyle { BorderedButtonStyle() } }
extension ButtonStyle where Self == BorderedProminentButtonStyle { public static var borderedProminent: BorderedProminentButtonStyle { BorderedProminentButtonStyle() } }
public enum LabelStyleKind { case titleAndIcon, iconOnly, titleOnly }
public enum ListStyleKind { case plain, insetGrouped }
public enum PickerStyleKind { case segmented, menu }
public struct SymbolEffectKind { public static let bounce = SymbolEffectKind(), pulse = SymbolEffectKind() }

// MARK: Gestes
public struct DragGestureValue {}
public struct DragGesture { public init(minimumDistance: CGFloat = 10) {}
    public func onChanged(_ f: @escaping (DragGestureValue) -> Void) -> DragGesture { self }
    public func onEnded(_ f: @escaping (DragGestureValue) -> Void) -> DragGesture { self } }

// MARK: Layout
public struct LayoutSubview { public func sizeThatFits(_ p: ProposedViewSize) -> CGSize { .zero }
    public func place(at: CGPoint, proposal: ProposedViewSize) {} }
public typealias LayoutSubviews = [LayoutSubview]
public protocol Layout { typealias Subviews = LayoutSubviews; associatedtype Cache = Void
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) }
extension Layout { public func callAsFunction<V: View>(@ViewBuilder _ content: () -> V) -> some View { content() } }

// MARK: Modificateurs
extension View {
    public func font(_ f: Font?) -> Self { self }
    public func fontWeight(_ w: Font.Weight?) -> Self { self }
    public func foregroundStyle<S: ShapeStyle>(_ s: S) -> Self { self }
    public func padding(_ length: CGFloat? = nil) -> Self { self }
    public func padding(_ edges: Edge.Set, _ length: CGFloat? = nil) -> Self { self }
    public func frame(width: CGFloat? = nil, height: CGFloat? = nil, alignment: Alignment = .center) -> Self { self }
    public func frame(minWidth: CGFloat? = nil, maxWidth: CGFloat? = nil, minHeight: CGFloat? = nil, maxHeight: CGFloat? = nil, alignment: Alignment = .center) -> Self { self }
    public func background<S: ShapeStyle>(_ s: S) -> Self { self }
    public func background<S: ShapeStyle, Sh: Shape>(_ s: S, in shape: Sh) -> Self { self }
    public func background<V: View>(alignment: Alignment = .center, @ViewBuilder _ content: () -> V) -> Self { self }
    public func overlay<V: View>(_ v: V) -> Self { self }
    public func overlay<V: View>(alignment: Alignment = .center, @ViewBuilder content: () -> V) -> Self { self }
    public func buttonStyle<S: ButtonStyle>(_ s: S) -> Self { self }
    public func shadow(color: Color = .black, radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> Self { self }
    public func scaleEffect(_ s: CGFloat) -> Self { self }
    public func brightness(_ b: Double) -> Self { self }
    public func animation<V: Equatable>(_ a: Animation?, value: V) -> Self { self }
    public func transition(_ t: AnyTransition) -> Self { self }
    public func contentShape<S: Shape>(_ s: S) -> Self { self }
    public func gesture(_ g: DragGesture) -> Self { self }
    public func onDisappear(perform: (() -> Void)? = nil) -> Self { self }
    public func onAppear(perform: (() -> Void)? = nil) -> Self { self }
    public func onTapGesture(perform: @escaping () -> Void) -> Self { self }
    public func onChange<V: Equatable>(of value: V, _ action: @escaping (V, V) -> Void) -> Self { self }
    public func accessibilityAddTraits(_ t: AccessibilityTraits) -> Self { self }
    public func accessibilityAction(_ f: @escaping () -> Void) -> Self { self }
    public func accessibilityLabel(_ s: String) -> Self { self }
    public func accessibilityHint(_ s: String) -> Self { self }
    public func accessibilityHidden(_ h: Bool) -> Self { self }
    public func offset(x: CGFloat = 0, y: CGFloat = 0) -> Self { self }
    public func accessibilityElement(children: AccessibilityChildBehavior = .ignore) -> Self { self }
    public func lineLimit(_ n: Int?) -> Self { self }
    public func lineLimit(_ r: ClosedRange<Int>) -> Self { self }
    public func minimumScaleFactor(_ f: CGFloat) -> Self { self }
    public func contentTransition(_ t: ContentTransition) -> Self { self }
    public func textCase(_ c: Text.Case?) -> Self { self }
    public func multilineTextAlignment(_ a: HorizontalAlignment) -> Self { self }
    public func labelStyle(_ s: LabelStyleKind) -> Self { self }
    public func listStyle(_ s: ListStyleKind) -> Self { self }
    public func pickerStyle(_ s: PickerStyleKind) -> Self { self }
    public func symbolEffect<V: Equatable>(_ e: SymbolEffectKind, value: V) -> Self { self }
    public func symbolEffect(_ e: SymbolEffectKind) -> Self { self }
    public func rotationEffect(_ a: Angle) -> Self { self }
    public func clipShape<S: Shape>(_ s: S) -> Self { self }
    public func ignoresSafeArea(_ regions: Int = 0, edges: Edge.Set = .all) -> Self { self }
    public func tint(_ c: Color?) -> Self { self }
    public func opacity(_ o: Double) -> Self { self }
    public func disabled(_ d: Bool) -> Self { self }
    public func id<ID: Hashable>(_ id: ID) -> Self { self }
    public func tag<V: Hashable>(_ v: V) -> Self { self }
    public func tabItem<V: View>(@ViewBuilder _ label: () -> V) -> Self { self }
    public func environment<V>(_ kp: WritableKeyPath<EnvironmentValues, V>, _ value: V) -> Self { self }
    public func environment<T: AnyObject & Observable>(_ obj: T?) -> Self { self }
    public func preferredColorScheme(_ c: ColorScheme?) -> Self { self }
    public func listRowBackground<V: View>(_ v: V?) -> Self { self }
    public func listRowSeparator(_ v: Visibility) -> Self { self }
    public func listRowInsets(_ i: EdgeInsets?) -> Self { self }
    public func scrollContentBackground(_ v: Visibility) -> Self { self }
    public func scrollIndicators(_ v: Visibility) -> Self { self }
    public func scrollDismissesKeyboard(_ m: ScrollDismissesKeyboardMode) -> Self { self }
    public func safeAreaInset<V: View>(edge: VerticalEdge, spacing: CGFloat? = nil, @ViewBuilder content: () -> V) -> Self { self }
    public func swipeActions<V: View>(edge: HorizontalEdge = .trailing, @ViewBuilder content: () -> V) -> Self { self }
    public func contextMenu<V: View>(@ViewBuilder menuItems: () -> V) -> Self { self }
    public func searchable(text: Binding<String>, placement: SearchFieldPlacement = .automatic, prompt: String) -> Self { self }
    public func navigationTitle(_ s: String) -> Self { self }
    public func navigationBarTitleDisplayMode(_ m: TitleDisplayMode) -> Self { self }
    public func navigationDestination<D: Hashable, V: View>(for: D.Type, @ViewBuilder destination: @escaping (D) -> V) -> Self { self }
    public func toolbar<V: View>(@ViewBuilder content: () -> V) -> Self { self }
    public func sheet<V: View>(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> V) -> Self { self }
    public func sheet<Item: Identifiable, V: View>(item: Binding<Item?>, @ViewBuilder content: @escaping (Item) -> V) -> Self { self }
    public func presentationDetents(_ d: Set<PresentationDetent>) -> Self { self }
    public func presentationDragIndicator(_ v: Visibility) -> Self { self }
    public func presentationBackground<S: ShapeStyle>(_ s: S) -> Self { self }
    public func alert<A: View, M: View>(_ title: String, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> Self { self }
    public func alert<A: View>(_ title: String, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A) -> Self { self }
    public func confirmationDialog<A: View, M: View>(_ title: String, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> Self { self }
    public func confirmationDialog<T, A: View, M: View>(_ title: String, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting data: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> Self { self }
    public func textInputAutocapitalization(_ a: TextInputAutocapitalization?) -> Self { self }
    public func submitLabel(_ l: SubmitLabel) -> Self { self }
    public func focused(_ b: FocusState<Bool>.Binding) -> Self { self }
    public func modelContainer(_ c: AnyObject) -> Self { self }
}
public enum VerticalEdge { case top, bottom }
extension Text { public enum Case { case uppercase, lowercase } }
extension FocusState { public typealias Binding = SwiftUI.Binding<Value> }
extension LabelStyleKind { }
