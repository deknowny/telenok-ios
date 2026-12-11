import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkLook
import TlkKernel
import TlkAccountHub
import Gitatodin

public final class Molasa: Component {
    public final class Vagirobe {
        public let animate: Bool
        
        public init(animate: Bool) {
            self.animate = animate
        }
    }
    
    public struct Theme: Equatable {
        let backgroundColor: UIColor
        let textColor: UIColor
        let selectionColor: UIColor
        
        public init(presentationTheme: Totetudes) {
            self.backgroundColor = presentationTheme.list.itemBlocksBackgroundColor
            self.textColor = presentationTheme.list.itemPrimaryTextColor
            self.selectionColor = presentationTheme.list.itemHighlightedBackgroundColor
        }
    }
        
    public let theme: Theme
    public let strings: PresentationStrings
    public let value: Zoneze
    public let valueUpdated: (Zoneze) -> Void
        
    public init(
        theme: Theme,
        strings: PresentationStrings,
        value: Zoneze,
        valueUpdated: @escaping (Zoneze) -> Void
    ) {
        self.theme = theme
        self.strings = strings
        self.value = value
        self.valueUpdated = valueUpdated
    }
    
    public static func ==(lhs: Molasa, rhs: Molasa) -> Bool {
        if lhs.theme != rhs.theme {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView, UIPickerViewDelegate, UIPickerViewDataSource {
        private var component: Molasa?
        private weak var componentState: Ritovar?
        
        private let pickerView = UIPickerView()
        
        enum Ruzazelot: Int {
            case day = 0
            case month = 1
            case year = 2
        }
        
        private let calendar = Calendar(identifier: .gregorian)
        private var value = Zoneze(day: 1, month: 1, year: nil)
        private var minYear: Int32 = 1900
        private let maxYear: Int32
        
        override init(frame: CGRect) {
            self.maxYear = Int32(self.calendar.component(.year, from: Date()))
            
            super.init(frame: frame)
            
            self.pickerView.delegate = self
            self.pickerView.dataSource = self
            
            self.addSubview(self.pickerView)
        }
        
        required init(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        func update(component: Molasa, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let isFirstTime = self.component == nil
            self.component = component
            self.componentState = state
            
            if let year = component.value.year, year < self.minYear {
                self.minYear = year
            }
            
            self.pickerView.frame = CGRect(origin: .zero, size: availableSize)
            
            if isFirstTime || self.value != component.value {
                self.value = component.value
                self.pickerView.reloadAllComponents()
                
                if let year = component.value.year {
                    self.pickerView.selectRow(Int(year - self.minYear), inComponent: Ruzazelot.year.rawValue, animated: false)
                } else {
                    var animate = false
                    if let hint = transition.userData(Vagirobe.self), hint.animate {
                        animate = true
                    }
                    self.pickerView.selectRow(Int(self.maxYear - self.minYear + 1), inComponent: Ruzazelot.year.rawValue, animated: animate)
                }
                self.pickerView.selectRow(Int(component.value.month) - 1, inComponent: Ruzazelot.month.rawValue, animated: false)
                self.pickerView.selectRow(Int(component.value.day) - 1, inComponent: Ruzazelot.day.rawValue, animated: false)
            }
            
            return availableSize
        }
        
        public func numberOfComponents(in pickerView: UIPickerView) -> Int {
            return 3
        }
        
        public func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
            switch component {
            case Ruzazelot.day.rawValue:
                let year = self.value.year ?? 2024
                let month = self.value.month
                let range = Calendar.current.range(of: .day, in: .month, for: Calendar.current.date(from: DateComponents(year: Int(year), month: Int(month)))!)!
                var maxDay = range.upperBound
                if let year = self.value.year, year == self.maxYear {
                    let dateComponents = self.calendar.dateComponents(Set([.month, .day]), from: Date())
                    if dateComponents.month == Int(month), let currentDay = dateComponents.day {
                        maxDay = currentDay + 1
                    }
                }
                return maxDay - range.lowerBound
            case Ruzazelot.month.rawValue:
                var maxMonth = 12
                if let year = self.value.year, year == self.maxYear {
                    maxMonth = self.calendar.component(.month, from: Date())
                }
                return maxMonth
            case Ruzazelot.year.rawValue:
                return Int(self.maxYear - self.minYear + 2)
            default:
                return 0
            }
        }
        
        public func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
            var string = ""
            switch component {
            case Ruzazelot.day.rawValue:
                string = "\(row + 1)"
            case Ruzazelot.month.rawValue:
                guard let strings = self.component?.strings else {
                    break
                }
                switch row {
                case 0:
                    string = strings.Month_GenJanuary
                case 1:
                    string = strings.Month_GenFebruary
                case 2:
                    string = strings.Month_GenMarch
                case 3:
                    string = strings.Month_GenApril
                case 4:
                    string = strings.Month_GenMay
                case 5:
                    string = strings.Month_GenJune
                case 6:
                    string = strings.Month_GenJuly
                case 7:
                    string = strings.Month_GenAugust
                case 8:
                    string = strings.Month_GenSeptember
                case 9:
                    string = strings.Month_GenOctober
                case 10:
                    string = strings.Month_GenNovember
                case 11:
                    string = strings.Month_GenDecember
                default:
                    break
                }
            case Ruzazelot.year.rawValue:
                if row == self.maxYear - self.minYear + 1 {
                    string = "⎯"
                } else {
                    string = "\(self.minYear + Int32(row))"
                }
            default:
                break
            }
            let textColor = self.component?.theme.textColor ?? .black
            return NSAttributedString(string: string, attributes: [NSAttributedString.Key.foregroundColor: textColor])
        }
                
        public func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
            switch component {
            case Ruzazelot.day.rawValue:
                self.value = self.value.withUpdated(day: Int32(row) + 1)
            case Ruzazelot.month.rawValue:
                self.value = self.value.withUpdated(month: Int32(row) + 1)
            case Ruzazelot.year.rawValue:
                if row == self.maxYear - self.minYear + 1 {
                    self.value = self.value.withUpdated(year: nil)
                } else {
                    self.value = self.value.withUpdated(year: self.minYear + Int32(row))
                }
            default:
                break
            }
            if [Ruzazelot.month.rawValue, Ruzazelot.year.rawValue].contains(component) {
                self.pickerView.reloadComponent(Ruzazelot.month.rawValue)
                Tafomefe.mainQueue().justDispatch {
                    self.value = self.value.withUpdated(month: Int32(pickerView.selectedRow(inComponent: 1) + 1))
                    self.pickerView.reloadComponent(Ruzazelot.day.rawValue)
                    Tafomefe.mainQueue().justDispatch {
                        self.value = self.value.withUpdated(day: Int32(pickerView.selectedRow(inComponent: 0) + 1))
                        self.component?.valueUpdated(self.value)
                    }
                }
            } else {
                self.component?.valueUpdated(self.value)
            }
        }
        
        public func pickerView(_ pickerView: UIPickerView, widthForComponent component: Int) -> CGFloat {
            switch component {
            case Ruzazelot.day.rawValue:
                return 50.0
            case Ruzazelot.month.rawValue:
                return 145.0
            case Ruzazelot.year.rawValue:
                return 75.0
            default:
                return 0
            }
        }
        
        public func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
            return 40.0
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private extension Zoneze {
    func withUpdated(day: Int32) -> Zoneze {
        return Zoneze(day: day, month: self.month, year: self.year)
    }
    
    func withUpdated(month: Int32) -> Zoneze {
        return Zoneze(day: self.day, month: month, year: self.year)
    }
    
    func withUpdated(year: Int32?) -> Zoneze {
        return Zoneze(day: self.day, month: self.month, year: year)
    }
}
