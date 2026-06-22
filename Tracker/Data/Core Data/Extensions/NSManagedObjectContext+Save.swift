import CoreData

extension NSManagedObjectContext {
    
    func saveContextIfNeeded() throws {
        guard hasChanges else {
            return
        }
        
        do {
            try save()
        } catch {
            rollback()
            
            AppLogger.nsManagedObjectContext.failure(
                "не удалось выполнить сохранение",
                error: error
            )
            
            throw error
        }
    }
}
