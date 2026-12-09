//
//  1657_Determine_if_Two_Strings_Are_Close.swift
//
//
//  Created by Neildeep Mishra on 09/12/26.
//
//
// Link: https://leetcode.com/problems/determine-if-two-strings-are-close/
// Category: Hash Map / Set
//
// Complexity:
// - Time: O(N + K log K) where N is string length and K <= 26 (effectively O(N))
// - Space: O(K) where K <= 26 unique lowercase letters (effectively O(1) auxiliary space)
//

class Solution {
    func closeStrings(_ word1: String, _ word2: String) -> Bool {
        guard word1.count == word2.count else { return false }
        
        var count1: [Character: Int] = [:]
        var count2: [Character: Int] = [:]
        count1.reserveCapacity(26)
        count2.reserveCapacity(26)
        
        for char in word1 {
            count1[char, default: 0] += 1
        }
        
        for char in word2 {
            count2[char, default: 0] += 1
        }
        
        // Two strings are close iff they share the exact same set of unique characters
        // and the exact same multiset (sorted list) of character frequencies.
        return count1.keys == count2.keys && count1.values.sorted() == count2.values.sorted()
    }
}

/*
 // MARK: - Alternative Approach 1 (Declarative Functional Swift)
 // Level: Idiomatic / Concise
 //
 // Uses `reduce(into:)` to construct both frequency maps declaratively without
 // explicit loop boilerplate.
 //
 // Real-World Trade-Offs:
 // - Compact and expressive for codebases favoring functional pipelines.
 // - Identical asymptotic performance to the primary solution.
 // - Time: O(N), Space: O(1) (bounded by 26 lowercase letters)
 
 class Solution {
     func closeStrings(_ word1: String, _ word2: String) -> Bool {
         guard word1.count == word2.count else { return false }
         
         let count1 = word1.reduce(into: [Character: Int]()) { $0[$1, default: 0] += 1 }
         let count2 = word2.reduce(into: [Character: Int]()) { $0[$1, default: 0] += 1 }
         
         return count1.keys == count2.keys && count1.values.sorted() == count2.values.sorted()
     }
 }
 */

/*
 // MARK: - Alternative Approach 2 (UTF-8 Byte Iteration + Fixed 26-Slot Counting Arrays)
 // Level: Systems / Low-Latency Performance
 //
 // Bypasses Swift's Unicode Extended Grapheme Cluster decoding by iterating directly over
 // UTF-8 code units (`word.utf8`) and storing counts in contiguous 26-element arrays.
 //
 // Real-World Trade-Offs:
 // - `word.utf8.count` runs in O(1) vs. O(N) for `String.count` on native UTF-8 strings.
 // - Eliminates hash-table allocations, hashing overhead, and grapheme boundary checks.
 // - Strictly limited to ASCII lowercase English letters ('a'...'z').
 // - Time: O(N), Space: O(1)
 
 class Solution {
     func closeStrings(_ word1: String, _ word2: String) -> Bool {
         guard word1.utf8.count == word2.utf8.count else { return false }
         
         var freq1 = [Int](repeating: 0, count: 26)
         var freq2 = [Int](repeating: 0, count: 26)
         let asciiA = Int(UInt8(ascii: "a"))
         
         for byte in word1.utf8 {
             freq1[Int(byte) - asciiA] += 1
         }
         
         for byte in word2.utf8 {
             freq2[Int(byte) - asciiA] += 1
         }
         
         // Verify identical character presence across both strings
         for i in 0..<26 {
             if (freq1[i] == 0) != (freq2[i] == 0) {
                 return false
             }
         }
         
         return freq1.sorted() == freq2.sorted()
     }
 }
 */

/*
 // MARK: - Alternative Approach 3 (Bitmask Character-Set Verification + Flat Arrays)
 // Level: Low-Level Bitwise Optimization
 //
 // Encodes the presence of each of the 26 lowercase letters into a single 32-bit unsigned
 // integer bitmask (`UInt32`), collapsing the character-set equality check into a single
 // O(1) CPU comparison instruction (`mask1 == mask2`).
 //
 // Real-World Trade-Offs:
 // - Fast-fails mismatched character sets before sorting frequency arrays.
 // - Ideal in high-throughput text processing or telemetry engines with fixed small alphabets.
 // - Time: O(N), Space: O(1)
 
 class Solution {
     func closeStrings(_ word1: String, _ word2: String) -> Bool {
         guard word1.utf8.count == word2.utf8.count else { return false }
         
         var freq1 = [Int](repeating: 0, count: 26)
         var freq2 = [Int](repeating: 0, count: 26)
         var mask1: UInt32 = 0
         var mask2: UInt32 = 0
         let asciiA = Int(UInt8(ascii: "a"))
         
         for byte in word1.utf8 {
             let idx = Int(byte) - asciiA
             freq1[idx] += 1
             mask1 |= (1 << idx)
         }
         
         for byte in word2.utf8 {
             let idx = Int(byte) - asciiA
             freq2[idx] += 1
             mask2 |= (1 << idx)
         }
         
         guard mask1 == mask2 else { return false }
         return freq1.sorted() == freq2.sorted()
     }
 }
 */

/*
 // MARK: - Alternative Approach 4 (Senior Production Architecture: Generic `Collection` Extension + Sort-Free Frequency Distribution)
 // Level: Scalable Library / Framework Design
 //
 // Generalizes the closeness invariant to any `Collection` of `Hashable` elements (full Unicode,
 // emojis, integer streams, or domain models). Replaces `O(K log K)` frequency sorting with a
 // frequency-of-frequencies hash map, guaranteeing strict O(N) time even when the alphabet size K
 // is unbounded.
 //
 // Real-World Trade-Offs:
 // - Scales cleanly to arbitrary Unicode text or high-cardinality event logs without O(K log K) sort cost.
 // - Slightly higher constant overhead than 26-slot arrays for small ASCII-only inputs.
 // - Time: O(N), Space: O(K) where K is the number of distinct elements
 
 extension Collection where Element: Hashable {
     /// Returns `true` if `self` can be transformed into `other` via arbitrary element swaps
     /// and bijective relabeling of existing distinct elements.
     func isClose(to other: Self) -> Bool {
         guard count == other.count else { return false }
         
         var freq1: [Element: Int] = [:]
         var freq2: [Element: Int] = [:]
         
         for element in self {
             freq1[element, default: 0] += 1
         }
         
         for element in other {
             freq2[element, default: 0] += 1
         }
         
         guard freq1.keys == freq2.keys else { return false }
         
         // Compare frequency multisets in strict O(K) time without sorting
         var frequencyDistribution: [Int: Int] = [:]
         frequencyDistribution.reserveCapacity(freq1.count)
         
         for count in freq1.values {
             frequencyDistribution[count, default: 0] += 1
         }
         
         for count in freq2.values {
             guard let remaining = frequencyDistribution[count], remaining > 0 else {
                 return false
             }
             frequencyDistribution[count] = remaining - 1
         }
         
         return true
     }
 }
 
 class Solution {
     func closeStrings(_ word1: String, _ word2: String) -> Bool {
         word1.isClose(to: word2)
     }
 }
 */
