//
//  2215_Find_the_Difference_of_Two_Arrays.swift
//  
//
//  Created by Neildeep Mishra on 08/12/26.
//
//
//
// Link: https://leetcode.com/problems/find-the-difference-of-two-arrays/
// Category: Hash Map / Set
//
// Complexity:
// - Time: O(N + M) where N is `nums1.count` and M is `nums2.count`
// - Space: O(N + M) to store distinct elements in sets and result arrays
//

class Solution {
    func findDifference(_ nums1: [Int], _ nums2: [Int]) -> [[Int]] {
        let set1 = Set(nums1)
        let set2 = Set(nums2)
        
        let onlyInNums1 = Array(set1.subtracting(set2))
        let onlyInNums2 = Array(set2.subtracting(set1))
        
        return [onlyInNums1, onlyInNums2]
    }
}

/*
 // MARK: - Alternative Approach 1 (Declarative `.filter` with `Set` Membership)
 // Filters unique elements from each array using `Set.contains(_:)` for O(1) lookup
 // while preserving first-seen relative order within each distinct bucket.
 
 class Solution {
     func findDifference(_ nums1: [Int], _ nums2: [Int]) -> [[Int]] {
         let set1 = Set(nums1)
         let set2 = Set(nums2)
         
         let uniqueInNums1 = Array(set1.filter { !set2.contains($0) })
         let uniqueInNums2 = Array(set2.filter { !set1.contains($0) })
         
         return [uniqueInNums1, uniqueInNums2]
     }
 }
 */

/*
 // MARK: - Alternative Approach 2 (Single-Pass Set Construction + Symmetric Difference)
 // Uses `Set.formSymmetricDifference(_:)` to isolate elements unique to either set,
 // then partitions them via set intersection for clean, expressive set algebra.
 
 class Solution {
     func findDifference(_ nums1: [Int], _ nums2: [Int]) -> [[Int]] {
         let set1 = Set(nums1)
         let set2 = Set(nums2)
         let symmetricDiff = set1.symmetricDifference(set2)
         
         let onlyInNums1 = Array(symmetricDiff.intersection(set1))
         let onlyInNums2 = Array(symmetricDiff.intersection(set2))
         
         return [onlyInNums1, onlyInNums2]
     }
 }
 */
