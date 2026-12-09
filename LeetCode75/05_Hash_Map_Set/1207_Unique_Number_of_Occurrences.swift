//
//  1207_Unique_Number_of_Occurences.swift
//  
//
//  Created by Neildeep Mishra on 08/12/26.
//
//
//
// Link: https://leetcode.com/problems/unique-number-of-occurrences/
// Category: Hash Map / Set
//
// Complexity:
// - Time: O(N) where N is the length of `arr`
// - Space: O(U) where U is the number of unique elements in `arr` (worst case O(N))
//

class Solution {
    func uniqueOccurrences(_ arr: [Int]) -> Bool {
        var counts: [Int: Int] = [:]
        for num in arr {
            counts[num, default: 0] += 1
        }
        
        var seenFrequencies = Set<Int>()
        seenFrequencies.reserveCapacity(counts.count)
        
        for frequency in counts.values {
            // `insert(_:)` returns `(inserted: Bool, memberAfterInsert: Element)`.
            // Evaluating `.inserted` performs membership check and insertion in a single hash lookup
            // while enabling immediate early exit on the first duplicate frequency.
            if !seenFrequencies.insert(frequency).inserted {
                return false
            }
        }
        
        return true
    }
}

/*
 // MARK: - Alternative Approach 1 (Declarative Functional Swift)
 // Level: Idiomatic / Concise
 //
 // Uses `reduce(into:)` to accumulate frequencies without intermediate array allocations,
 // followed by `Set` cardinality comparison.
 //
 // Real-World Trade-Offs:
 // - High readability and minimal boilerplate.
 // - Sacrifices early exit during duplicate detection because all values are hashed into the `Set`
 //   before `.count` is compared.
 // - Time: O(N), Space: O(U)
 
 class Solution {
     func uniqueOccurrences(_ arr: [Int]) -> Bool {
         let counts = arr.reduce(into: [Int: Int]()) { dict, num in
             dict[num, default: 0] += 1
         }
         return Set(counts.values).count == counts.count
     }
 }
 */

/*
 // MARK: - Alternative Approach 2 (Sort-and-Scan: Hash-Map-Free Frequency Extraction)
 // Level: Memory-Constrained / Predictable Allocation
 //
 // Eliminates the key-to-frequency hash map by sorting the input and measuring contiguous runs.
 //
 // Real-World Trade-Offs:
 // - Avoids hash-table memory overhead and potential hash-collision degradation on adversarial inputs.
 // - Ideal when input data arrives pre-sorted (dropping time complexity to O(N)) or when
 //   dictionary memory overhead is undesirable.
 // - Time: O(N log N) due to sorting, Space: O(N) for sorted copy (or O(U) auxiliary if sorted in-place)
 
 class Solution {
     func uniqueOccurrences(_ arr: [Int]) -> Bool {
         let sorted = arr.sorted()
         var seenFrequencies = Set<Int>()
         var i = 0
         
         while i < sorted.count {
             let runStart = i
             while i < sorted.count && sorted[i] == sorted[runStart] {
                 i += 1
             }
             let frequency = i - runStart
             if !seenFrequencies.insert(frequency).inserted {
                 return false
             }
         }
         
         return true
     }
 }
 */

/*
 // MARK: - Alternative Approach 3 (Zero-Hash Flat Counting Arrays — Domain-Bounded Optimization)
 // Level: Systems / Low-Latency Performance
 //
 // Exploits the known bounded input domain (-1000 <= arr[i] <= 1000, 1 <= arr.count <= 1000)
 // to replace both `Dictionary` and `Set` with contiguous flat arrays.
 //
 // Real-World Trade-Offs:
 // - Zero hashing overhead, zero hash-bucket collisions, and superior CPU L1/L2 cache locality.
 // - Deterministic worst-case latency (immune to hash-flooding / HashDoS attacks).
 // - Only viable when value domains are strictly bounded; does not scale to unbounded 64-bit `Int` ranges.
 // - Time: O(N + K) where K = 2001 (domain size), Space: O(K + N)
 
 class Solution {
     func uniqueOccurrences(_ arr: [Int]) -> Bool {
         let offset = 1000
         var valueCounts = [Int](repeating: 0, count: 2001)
         
         for num in arr {
             valueCounts[num + offset] += 1
         }
         
         // Maximum possible frequency of any element is `arr.count`
         var seenFrequency = [Bool](repeating: false, count: arr.count + 1)
         for count in valueCounts where count > 0 {
             if seenFrequency[count] {
                 return false
             }
             seenFrequency[count] = true
         }
         
         return true
     }
 }
 */

/*
 // MARK: - Alternative Approach 4 (Senior Production Architecture: Generic `Sequence` Extension + Early Mathematical Bounds)
 // Level: Scalable Library / Framework Design
 //
 // Encapsulates the algorithm as a reusable, type-agnostic extension on `Collection` for any `Hashable` element.
 // Applies capacity pre-allocation to prevent dynamic buffer reallocations under high-throughput workloads,
 // and short-circuits impossible cases via the triangular number bound: if `U` unique elements all had
 // distinct frequencies (at least 1, 2, ..., U), the total element count must be at least U * (U + 1) / 2.
 //
 // Real-World Trade-Offs:
 // - Reusable across strings, UUIDs, custom models, and telemetry streams.
 // - Pigeonhole / triangular bound rejects dense-key inputs in O(1) after frequency aggregation without
 //   even allocating the `Set<Int>`.
 // - Time: O(N), Space: O(U)
 
 extension Collection where Element: Hashable {
     /// Returns `true` if every distinct element in the collection appears a unique number of times.
     func hasUniqueElementFrequencies() -> Bool {
         var frequencies: [Element: Int] = [:]
         // Pre-allocating avoids repeated heap reallocations and rehashing for large collections
         frequencies.reserveCapacity(Swift.min(count, 64))
         
         for element in self {
             frequencies[element, default: 0] += 1
         }
         
         // Mathematical early exit (Triangular Number / Pigeonhole Principle):
         // U distinct positive frequencies require at least 1 + 2 + ... + U = U * (U + 1) / 2 total elements.
         let uniqueCount = frequencies.count
         if uniqueCount * (uniqueCount + 1) / 2 > count {
             return false
         }
         
         var seenFrequencies = Set<Int>()
         seenFrequencies.reserveCapacity(uniqueCount)
         
         for frequency in frequencies.values {
             if !seenFrequencies.insert(frequency).inserted {
                 return false
             }
         }
         
         return true
     }
 }
 
 class Solution {
     func uniqueOccurrences(_ arr: [Int]) -> Bool {
         arr.hasUniqueElementFrequencies()
     }
 }
 */
