import SwiftUI

struct NeoTheme {
    static let primaryBlack = Color.black
    static let primaryWhite = Color.white
    static let accentYellow = Color(red: 1.0, green: 0.9, blue: 0.0) // #FFEB3B
    static let accentPink = Color(red: 1.0, green: 0.4, blue: 0.7) // #FF69B4
    static let accentBlue = Color(red: 0.2, green: 0.6, blue: 1.0)
    static let errorRed = Color(red: 1.0, green: 0.2, blue: 0.2)
    
    static let borderWidth: CGFloat = 3.0
    static let shadowOffset: CGFloat = 4.0
    static let cornerRadius: CGFloat = 0.0 
}

struct NeoCardModifier: ViewModifier {
    var backgroundColor: Color = NeoTheme.primaryWhite
    
    func body(content: Content) -> some View {
        content
            .padding()
            .background(backgroundColor)
            .overlay(
                Rectangle()
                    .stroke(NeoTheme.primaryBlack, lineWidth: NeoTheme.borderWidth)
            )
            .background(
                Rectangle()
                    .fill(NeoTheme.primaryBlack)
                    .offset(x: NeoTheme.shadowOffset, y: NeoTheme.shadowOffset)
            )
    }
}

struct NeoButtonModifier: ViewModifier {
    var backgroundColor: Color = NeoTheme.accentYellow
    
    func body(content: Content) -> some View {
        content
            .font(.headline.bold())
            .foregroundColor(NeoTheme.primaryBlack)
            .padding()
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .overlay(
                Rectangle()
                    .stroke(NeoTheme.primaryBlack, lineWidth: NeoTheme.borderWidth)
            )
            .background(
                Rectangle()
                    .fill(NeoTheme.primaryBlack)
                    .offset(x: NeoTheme.shadowOffset, y: NeoTheme.shadowOffset)
            )
    }
}

struct NeoTextFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(NeoTheme.primaryWhite)
            .foregroundColor(NeoTheme.primaryBlack)
            .overlay(
                Rectangle()
                    .stroke(NeoTheme.primaryBlack, lineWidth: NeoTheme.borderWidth)
            )
            .background(
                Rectangle()
                    .fill(NeoTheme.primaryBlack)
                    .offset(x: NeoTheme.shadowOffset, y: NeoTheme.shadowOffset)
            )
    }
}

extension View {
    func neoCard(color: Color = NeoTheme.primaryWhite) -> some View {
        self.modifier(NeoCardModifier(backgroundColor: color))
    }
    
    func neoButton(color: Color = NeoTheme.accentYellow) -> some View {
        self.modifier(NeoButtonModifier(backgroundColor: color))
    }
    
    func neoTextField() -> some View {
        self.modifier(NeoTextFieldModifier())
    }
}

#Preview {
    VStack(spacing: 30) {
        Text("Neo Brutalism")
            .font(.title)
            .fontWeight(.black)
            .neoCard()
        
        Button("Click Me") {}
            .neoButton(color: NeoTheme.accentPink)
        
        TextField("Placeholder", text: .constant(""))
            .neoTextField()
            .padding(.horizontal)
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.gray.opacity(0.1))
}
