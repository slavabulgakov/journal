func applicationWillEnterForeground(_ application: UIApplication) {
        guard UIPasteboard.general.hasStrings, let string = UIPasteboard.general.string else { return }
        let alert = UIAlertController(title: "The pasteboard has: \(string)", message: "Do you want to import it?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "No", style: .cancel))
        alert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { _ in
            let vc = ImportViewController(string: string)
            self.window?.rootViewController?.present(vc, animated: true)
        }))
        window?.rootViewController?.present(alert, animated: true)
    }