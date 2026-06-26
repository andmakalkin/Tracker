import OSLog

extension Logger {
    
    func success(
        _ message: String,
        function: StaticString = #function
    ) {
        let functionName = shortFunctionName(from: function)
        
        self.notice(
            "✅ \(functionName, privacy: .public): \(message, privacy: .public)"
        )
    }
    
    func information(
        _ message: String,
        function: StaticString = #function
    ) {
        let functionName = shortFunctionName(from: function)
        
        self.info(
            "ℹ️ \(functionName, privacy: .public): \(message, privacy: .public)"
        )
    }
    
    func logWarning(
        _ message: String,
        function: StaticString = #function
    ) {
        let functionName = shortFunctionName(from: function)
        
        self.warning(
            "⚠️ \(functionName, privacy: .public): \(message, privacy: .public)"
        )
    }
    
    func failure(
        _ message: String,
        error: Error? = nil,
        function: StaticString = #function
    ) {
        let functionName = shortFunctionName(from: function)
        
        if let error {
            self.error(
                "❌ \(functionName, privacy: .public): \(message, privacy: .public). Error: \(String(describing: error), privacy: .public)"
            )
        } else {
            self.error(
                "❌ \(functionName, privacy: .public): \(message, privacy: .public)"
            )
        }
    }
    
    private func shortFunctionName(from function: StaticString) -> String {
        String(describing: function)
            .components(separatedBy: "(")
            .first ?? String(describing: function)
    }
}
